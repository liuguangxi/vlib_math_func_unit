"""
Fixed-point reference model for the mfu_log2 series RTL.
"""

import math
from functools import cache

"""Constants for w16"""
_W16_SEGMENTS = 256
_W16_COEFF_FRAC_BITS = 2
_W16_COEFF_SCALE = 1 << _W16_COEFF_FRAC_BITS
_W16_OUTPUT_SCALE = 1 << 16

"""Constants for w20"""
_W20_SEGMENTS = 64
_W20_COEFF_FRAC_BITS = 2
_W20_COEFF_SCALE = 1 << _W20_COEFF_FRAC_BITS
_W20_OUTPUT_SCALE = 1 << 20

"""Constants for w24"""
_W24_SEGMENTS = 256
_W24_COEFF_FRAC_BITS = 2
_W24_COEFF_SCALE = 1 << _W24_COEFF_FRAC_BITS
_W24_OUTPUT_SCALE = 1 << 24


def _round_positive(value: float) -> int:
    """Round a non-negative value to the nearest integer, with ties upward."""

    return math.floor(value + 0.5)


def mfu_log2_w4(a: int) -> int:
    """Return the log2 approximation corresponding to parameter w = 4.
    Input:
        a: 5 bits unsigned integer, value range [16, 31], fixed-point format ufix(5,4)
    Return:
        4 bits unsigned integer, fixed-point format ufix(4,4)
    """

    if not 16 <= a <= 31:
        raise ValueError("a must be in the range [16, 31]")

    a_flt = a / 16
    z_flt = math.log2(a_flt)
    z = round(z_flt * 16)
    return z


def mfu_log2_w8(a: int) -> int:
    """Return the log2 approximation corresponding to parameter w = 8.
    Input:
        a: 9 bits unsigned integer, value range [256, 511], fixed-point format ufix(9,8)
    Return:
        9 bits unsigned integer, fixed-point format ufix(8,8)
    """

    if not 256 <= a <= 511:
        raise ValueError("a must be in the range [256, 511]")

    a_flt = a / 256
    z_flt = math.log2(a_flt)
    z = round(z_flt * 256)
    return z


def mfu_log2_w12(a: int) -> int:
    """Return the log2 approximation corresponding to parameter w = 12.
    Input:
        a: 13 bits unsigned integer, value range [4096, 8191], fixed-point format ufix(13,12)
    Return:
        12 bits unsigned integer, fixed-point format ufix(12,12)
    """

    if not 4096 <= a <= 8191:
        raise ValueError("a must be in the range [4096, 8191]")

    a_flt = a / 4096
    z_flt = math.log2(a_flt)
    z = round(z_flt * 4096)
    return z


def _w16_coefficients(segment: int) -> tuple[int, int]:
    """Return the Q8 base and linear slope for one equal-width segment."""

    x = segment / _W16_SEGMENTS
    next_x = (segment + 1) / _W16_SEGMENTS
    base = _round_positive(math.log2(1.0 + x) * _W16_OUTPUT_SCALE * _W16_COEFF_SCALE)
    next_base = math.log2(1.0 + next_x) * _W16_OUTPUT_SCALE
    slope = _round_positive((next_base - (base / _W16_COEFF_SCALE)) * _W16_COEFF_SCALE)
    return base, slope


def mfu_log2_w16(a: int) -> int:
    """Return the log2 approximation corresponding to parameter w = 16.
    Input:
        a: 17 bits unsigned integer, value range [65536, 131071], fixed-point format ufix(17,16)
    Return:
        16 bits unsigned integer, fixed-point format ufix(16,16)
    """

    if not 65536 <= a <= 131071:
        raise ValueError("a must be in the range [65536, 131071]")

    fraction = a - (1 << 16)
    segment = fraction >> 8
    remainder = fraction & 0xFF
    base, slope = _w16_coefficients(segment)
    numerator = (base << 8) + (slope * remainder)
    z = (numerator + (1 << (_W16_COEFF_FRAC_BITS + 7))) >> (_W16_COEFF_FRAC_BITS + 8)
    return z


@cache
def _w20_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 quadratic interpolation coefficients for one segment."""

    x0 = segment / _W20_SEGMENTS
    x1 = (segment + 1) / _W20_SEGMENTS
    xm = (x0 + x1) / 2.0
    y0 = math.log2(1.0 + x0) * _W20_OUTPUT_SCALE
    y1 = math.log2(1.0 + x1) * _W20_OUTPUT_SCALE
    ym = math.log2(1.0 + xm) * _W20_OUTPUT_SCALE
    scale = _W20_COEFF_SCALE
    base = _round_positive(y0 * scale)
    delta = _round_positive((y1 - y0) * scale)
    curve = math.floor((ym - (y0 + y1) / 2.0) * scale + 0.5)
    return base, delta, curve


def mfu_log2_w20(a: int) -> int:
    """Return the log2 approximation corresponding to parameter w = 20.
    Input:
        a: 21 bits unsigned integer, value range [1048576, 2097151], fixed-point format ufix(21,20)
    Return:
        20 bits unsigned integer, fixed-point format ufix(20,20)
    """

    if not 1048576 <= a <= 2097151:
        raise ValueError("a must be in the range [1048576, 2097151]")

    fraction = a - (1 << 20)
    segment = fraction >> 14
    remainder = fraction & 0x3FFF
    base, delta, curve = _w20_coefficients(segment)
    width = 1 << 14
    denominator = width * width * _W20_COEFF_SCALE
    numerator = (
        (base * width * width)
        + (delta * remainder * width)
        + (4 * curve * remainder * (width - remainder))
    )
    z = (numerator + (denominator // 2)) // denominator
    return z


@cache
def _w24_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 endpoint/midpoint coefficients for one segment."""

    x0 = segment / _W24_SEGMENTS
    x1 = (segment + 1) / _W24_SEGMENTS
    xm = (x0 + x1) / 2.0
    y0 = math.log2(1.0 + x0) * _W24_OUTPUT_SCALE
    y1 = math.log2(1.0 + x1) * _W24_OUTPUT_SCALE
    ym = math.log2(1.0 + xm) * _W24_OUTPUT_SCALE
    scale = _W24_COEFF_SCALE
    base = _round_positive(y0 * scale)
    delta = _round_positive((y1 - y0) * scale)
    curve = _round_positive((ym - (y0 + y1) / 2.0) * scale)
    return base, delta, curve


def mfu_log2_w24(a: int) -> int:
    """Return the log2 approximation corresponding to parameter w = 24.
    Input:
        a: 25 bits unsigned integer, value range [16777216, 33554431], fixed-point format ufix(25,24)
    Return:
        24 bits unsigned integer, fixed-point format ufix(24,24)
    """

    if not 16777216 <= a <= 33554431:
        raise ValueError("a must be in the range [16777216, 33554431]")

    fraction = a - (1 << 24)
    segment = fraction >> 16
    remainder = fraction & 0xFFFF
    base, delta, curve = _w24_coefficients(segment)
    width = 1 << 16
    denominator = width * width * _W24_COEFF_SCALE
    numerator = (
        (base * width * width)
        + (delta * remainder * width)
        + (4 * curve * remainder * (width - remainder))
    )
    z = (numerator + (denominator // 2)) // denominator
    return z
