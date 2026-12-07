"""
Fixed-point reference model for the mfu_recip series RTL.
"""

import math
from functools import cache

"""Constants for w16"""
_W16_SEGMENTS = 256
_W16_COEFF_FRAC_BITS = 2
_W16_COEFF_SCALE = 1 << _W16_COEFF_FRAC_BITS
_W16_INPUT_SCALE = 1 << 16
_W16_OUTPUT_SCALE = 1 << 16

"""Constants for w20"""
_W20_SEGMENTS = 64
_W20_COEFF_FRAC_BITS = 2
_W20_COEFF_SCALE = 1 << _W20_COEFF_FRAC_BITS
_W20_INPUT_SCALE = 1 << 20
_W20_OUTPUT_SCALE = 1 << 20

"""Constants for w24"""
_W24_SEGMENTS = 256
_W24_COEFF_FRAC_BITS = 2
_W24_COEFF_SCALE = 1 << _W24_COEFF_FRAC_BITS
_W24_INPUT_SCALE = 1 << 24
_W24_OUTPUT_SCALE = 1 << 24


def _round_positive(value: float) -> int:
    """Round a non-negative value to the nearest integer, with ties upward."""

    return math.floor(value + 0.5)


def mfu_recip_w4(a: int) -> int:
    """Return the reciprocal approximation corresponding to parameter w = 4.
    Input:
        a: 5 bits unsigned integer, value range [16, 31], fixed-point format ufix(5,4)
    Return:
        5 bits unsigned integer, fixed-point format ufix(5,4)
    """

    if not 16 <= a <= 31:
        raise ValueError("a must be in the range [16, 31]")

    z_flt = 16 / a
    z = round(z_flt * 16)
    return z


def mfu_recip_w8(a: int) -> int:
    """Return the reciprocal approximation corresponding to parameter w = 8.
    Input:
        a: 9 bits unsigned integer, value range [256, 511], fixed-point format ufix(9,8)
    Return:
        9 bits unsigned integer, fixed-point format ufix(9,8)
    """

    if not 256 <= a <= 511:
        raise ValueError("a must be in the range [256, 511]")

    z_flt = 256 / a
    z = round(z_flt * 256)
    return z


def mfu_recip_w12(a: int) -> int:
    """Return the reciprocal approximation corresponding to parameter w = 12.
    Input:
        a: 13 bits unsigned integer, value range [4096, 8191], fixed-point format ufix(13,12)
    Return:
        13 bits unsigned integer, fixed-point format ufix(13,12)
    """

    if not 4096 <= a <= 8191:
        raise ValueError("a must be in the range [4096, 8191]")

    z_flt = 4096 / a
    z = round(z_flt * 4096)
    return z


@cache
def _w16_coefficients(segment: int) -> tuple[int, int]:
    """Return the Q2 base and slope for one equal-width segment."""

    a0 = _W16_INPUT_SCALE + segment * (_W16_INPUT_SCALE // _W16_SEGMENTS)
    a1 = a0 + (_W16_INPUT_SCALE // _W16_SEGMENTS)
    base = _round_positive((_W16_OUTPUT_SCALE * _W16_OUTPUT_SCALE / a0) * _W16_COEFF_SCALE)
    slope = _round_positive(
        (
            (_W16_OUTPUT_SCALE * _W16_OUTPUT_SCALE / a0)
            - (_W16_OUTPUT_SCALE * _W16_OUTPUT_SCALE / a1)
        )
        * _W16_COEFF_SCALE
    )
    return base, slope


def mfu_recip_w16(a: int) -> int:
    """Return the reciprocal approximation corresponding to parameter w = 16.
    Input:
        a: 17 bits unsigned integer, value range [65536, 131071], fixed-point format ufix(17,16)
    Return:
        17 bits unsigned integer, fixed-point format ufix(17,16)
    """

    if not 65536 <= a <= 131071:
        raise ValueError("a must be in the range [65536, 131071]")

    fraction = a - _W16_INPUT_SCALE
    segment = fraction >> 8
    remainder = fraction & 0xFF
    base, slope = _w16_coefficients(segment)
    numerator = (base << 8) - (slope * remainder)
    z = (numerator + (1 << 9)) >> 10
    return z


@cache
def _w20_coefficients(segment: int) -> tuple[int, int, int]:
    """Return the Q2 base, positive drop, and convex correction."""

    segment_width = _W20_INPUT_SCALE // _W20_SEGMENTS
    a0 = _W20_INPUT_SCALE + segment * segment_width
    a1 = a0 + segment_width
    am = a0 + (segment_width // 2)
    output_scale_squared = _W20_OUTPUT_SCALE * _W20_OUTPUT_SCALE
    y0 = output_scale_squared / a0
    y1 = output_scale_squared / a1
    ym = output_scale_squared / am
    base = _round_positive(y0 * _W20_COEFF_SCALE)
    delta = _round_positive((y0 - y1) * _W20_COEFF_SCALE)
    curve = _round_positive(((y0 + y1) / 2 - ym) * _W20_COEFF_SCALE)
    return base, delta, curve


def mfu_recip_w20(a: int) -> int:
    """Return the reciprocal approximation corresponding to parameter w = 20.
    Input:
        a: 21 bits unsigned integer, value range [1048576, 2097151], fixed-point format ufix(21,20)
    Return:
        21 bits unsigned integer, fixed-point format ufix(21,20)
    """

    if not 1048576 <= a <= 2097151:
        raise ValueError("a must be in the range [1048576, 2097151]")

    segment_width = _W20_INPUT_SCALE // _W20_SEGMENTS
    fraction = a - _W20_INPUT_SCALE
    segment = fraction // segment_width
    remainder = fraction % segment_width
    remainder_complement = segment_width - remainder
    base, delta, curve = _w20_coefficients(segment)
    numerator = (
        (base * segment_width * segment_width)
        - (delta * remainder * segment_width)
        - (4 * curve * remainder * remainder_complement)
    )
    rounding_bias = 2 * segment_width * segment_width
    z = (numerator + rounding_bias) >> 30
    return z


@cache
def _w24_coefficients(segment: int) -> tuple[int, int, int]:
    """Return the Q2 base, positive endpoint drop, and convex correction."""

    segment_width = _W24_INPUT_SCALE // _W24_SEGMENTS
    a0 = _W24_INPUT_SCALE + segment * segment_width
    a1 = a0 + segment_width
    am = a0 + (segment_width // 2)
    output_scale_squared = _W24_OUTPUT_SCALE * _W24_OUTPUT_SCALE
    y0 = output_scale_squared / a0
    y1 = output_scale_squared / a1
    ym = output_scale_squared / am
    base = _round_positive(y0 * _W24_COEFF_SCALE)
    delta = _round_positive((y0 - y1) * _W24_COEFF_SCALE)
    curve = _round_positive(((y0 + y1) / 2 - ym) * _W24_COEFF_SCALE)
    return base, delta, curve


def mfu_recip_w24(a: int) -> int:
    """Return the reciprocal approximation corresponding to parameter w = 24.
    Input:
        a: 25 bits unsigned integer, value range [16777216, 33554431], fixed-point format ufix(25,24)
    Return:
        25 bits unsigned integer, fixed-point format ufix(25,24)
    """

    if not 16777216 <= a <= 33554431:
        raise ValueError("a must be in the range [16777216, 33554431]")

    segment_width = _W24_INPUT_SCALE // _W24_SEGMENTS
    fraction = a - _W24_INPUT_SCALE
    segment = fraction // segment_width
    remainder = fraction % segment_width
    remainder_complement = segment_width - remainder
    base, delta, curve = _w24_coefficients(segment)
    numerator = (
        (base * segment_width * segment_width)
        - (delta * remainder * segment_width)
        - (4 * curve * remainder * remainder_complement)
    )
    rounding_bias = 2 * segment_width * segment_width
    z = (numerator + rounding_bias) >> 34
    return z
