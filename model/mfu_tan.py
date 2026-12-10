"""
Fixed-point reference model for the mfu_tan series RTL.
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


def mfu_tan_w4(a: int) -> int:
    """Return the tangent approximation corresponding to parameter w = 4.
    Input:
        a: 4 bits unsigned integer, value range [0, 15], fixed-point format ufix(4,6)
    Return:
        4 bits unsigned integer, fixed-point format ufix(4,4)
    """

    if not 0 <= a <= 15:
        raise ValueError("a must be in the range [0, 15]")

    a_flt = a / 64
    z_flt = math.tan(math.pi * a_flt)
    z = round(z_flt * 16)
    return z


def mfu_tan_w8(a: int) -> int:
    """Return the tangent approximation corresponding to parameter w = 8.
    Input:
        a: 8 bits unsigned integer, value range [0, 255], fixed-point format ufix(8,10)
    Return:
        8 bits unsigned integer, fixed-point format ufix(8,8)
    """

    if not 0 <= a <= 255:
        raise ValueError("a must be in the range [0, 255]")

    a_flt = a / 1024
    z_flt = math.tan(math.pi * a_flt)
    z = round(z_flt * 256)
    return z


def mfu_tan_w12(a: int) -> int:
    """Return the tangent approximation corresponding to parameter w = 12.
    Input:
        a: 12 bits unsigned integer, value range [0, 4095], fixed-point format ufix(12,14)
    Return:
        12 bits unsigned integer, fixed-point format ufix(12,12)
    """

    if not 0 <= a <= 4095:
        raise ValueError("a must be in the range [0, 4095]")

    a_flt = a / 16384
    z_flt = math.tan(math.pi * a_flt)
    z = round(z_flt * 4096)
    return z


@cache
def _w16_coefficients(segment: int) -> tuple[int, int]:
    """Return the Q2 base and linear slope for one equal-width segment."""

    x0 = segment / _W16_SEGMENTS
    x1 = (segment + 1) / _W16_SEGMENTS
    y0 = math.tan(math.pi * x0 / 4.0) * _W16_OUTPUT_SCALE
    y1 = math.tan(math.pi * x1 / 4.0) * _W16_OUTPUT_SCALE
    base = _round_positive(y0 * _W16_COEFF_SCALE)
    slope = _round_positive((y1 - y0) * _W16_COEFF_SCALE)
    return base, slope


def mfu_tan_w16(a: int) -> int:
    """Return the tangent approximation corresponding to parameter w = 16.
    Input:
        a: 16 bits unsigned integer, value range [0, 65535], fixed-point format ufix(16,18)
    Return:
        16 bits unsigned integer, fixed-point format ufix(16,16)
    """

    if not 0 <= a <= 65535:
        raise ValueError("a must be in the range [0, 65535]")

    segment = a >> 8
    remainder = a & 0xFF
    base, slope = _w16_coefficients(segment)
    numerator = (base << 8) + (slope * remainder)
    z = (numerator + (1 << 9)) >> 10
    return z


@cache
def _w20_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 endpoint and sag coefficients for one quadratic segment."""

    x0 = segment / _W20_SEGMENTS
    x1 = (segment + 1) / _W20_SEGMENTS
    xm = (x0 + x1) / 2.0
    y0 = math.tan(math.pi * x0 / 4.0) * _W20_OUTPUT_SCALE
    y1 = math.tan(math.pi * x1 / 4.0) * _W20_OUTPUT_SCALE
    ym = math.tan(math.pi * xm / 4.0) * _W20_OUTPUT_SCALE
    base = _round_positive(y0 * _W20_COEFF_SCALE)
    delta = _round_positive((y1 - y0) * _W20_COEFF_SCALE)
    sag = _round_positive(((y0 + y1) / 2.0 - ym) * _W20_COEFF_SCALE)
    return base, delta, sag


def mfu_tan_w20(a: int) -> int:
    """Return the tangent approximation corresponding to parameter w = 20.
    Input:
        a: 20 bits unsigned integer, value range [0, 1048575], fixed-point format ufix(20,22)
    Return:
        20 bits unsigned integer, fixed-point format ufix(20,20)
    """

    if not 0 <= a <= 1048575:
        raise ValueError("a must be in the range [0, 1048575]")

    segment_width = 1 << 14
    segment = a >> 14
    remainder = a & (segment_width - 1)
    base, delta, sag = _w20_coefficients(segment)
    denominator = 4 * segment_width * segment_width
    numerator = (
        (base * segment_width * segment_width)
        + (delta * remainder * segment_width)
        - (4 * sag * remainder * (segment_width - remainder))
    )
    z = (numerator + (denominator // 2)) // denominator
    return z


@cache
def _w24_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 endpoint and sag coefficients for one quadratic segment."""

    x0 = segment / _W24_SEGMENTS
    x1 = (segment + 1) / _W24_SEGMENTS
    xm = (x0 + x1) / 2.0
    y0 = math.tan(math.pi * x0 / 4.0) * _W24_OUTPUT_SCALE
    y1 = math.tan(math.pi * x1 / 4.0) * _W24_OUTPUT_SCALE
    ym = math.tan(math.pi * xm / 4.0) * _W24_OUTPUT_SCALE
    base = _round_positive(y0 * _W24_COEFF_SCALE)
    delta = _round_positive((y1 - y0) * _W24_COEFF_SCALE)
    sag = _round_positive(((y0 + y1) / 2.0 - ym) * _W24_COEFF_SCALE)
    return base, delta, sag


def mfu_tan_w24(a: int) -> int:
    """Return the tangent approximation corresponding to parameter w = 24.
    Input:
        a: 24 bits unsigned integer, value range [0, 16777215], fixed-point format ufix(24,26)
    Return:
        24 bits unsigned integer, fixed-point format ufix(24,24)
    """

    if not 0 <= a <= 16777215:
        raise ValueError("a must be in the range [0, 16777215]")

    segment_width = 1 << 16
    segment = a >> 16
    remainder = a & (segment_width - 1)
    base, delta, sag = _w24_coefficients(segment)
    denominator = 4 * segment_width * segment_width
    numerator = (
        (base * segment_width * segment_width)
        + (delta * remainder * segment_width)
        - (4 * sag * remainder * (segment_width - remainder))
    )
    z = (numerator + (denominator // 2)) // denominator
    return z
