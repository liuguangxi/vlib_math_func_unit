"""
Fixed-point reference model for the mfu_atan series RTL.
"""

import math
from functools import cache

"""Constants for w16"""
_W16_SEGMENTS = 256
_W16_COEFF_FRAC_BITS = 2
_W16_COEFF_SCALE = 1 << _W16_COEFF_FRAC_BITS
_W16_OUTPUT_SCALE = 1 << 18

"""Constants for w20"""
_W20_SEGMENTS = 64
_W20_COEFF_FRAC_BITS = 2
_W20_COEFF_SCALE = 1 << _W20_COEFF_FRAC_BITS
_W20_OUTPUT_SCALE = 1 << 22

"""Constants for w24"""
_W24_SEGMENTS = 256
_W24_COEFF_FRAC_BITS = 2
_W24_COEFF_SCALE = 1 << _W24_COEFF_FRAC_BITS
_W24_OUTPUT_SCALE = 1 << 26


def _round_positive(value: float) -> int:
    """Round a non-negative value to the nearest integer, with ties upward."""

    return math.floor(value + 0.5)


def mfu_atan_w4(a: int) -> int:
    """Return the inverse tangent approximation for parameter w = 4.
    Input:
        a: 4 bits unsigned integer, value range [0, 15], fixed-point format ufix(4,4)
    Return:
        4 bits unsigned integer, fixed-point format ufix(4,6)
    """

    if not 0 <= a <= 15:
        raise ValueError("a must be in the range [0, 15]")

    a_flt = a / 16
    z_flt = math.atan(a_flt) / math.pi
    z = round(z_flt * 64)
    return z


def mfu_atan_w8(a: int) -> int:
    """Return the inverse tangent approximation for parameter w = 8.
    Input:
        a: 8 bits unsigned integer, value range [0, 255], fixed-point format ufix(8,8)
    Return:
        8 bits unsigned integer, fixed-point format ufix(8,10)
    """

    if not 0 <= a <= 255:
        raise ValueError("a must be in the range [0, 255]")

    a_flt = a / 256
    z_flt = math.atan(a_flt) / math.pi
    z = round(z_flt * 1024)
    return z


def mfu_atan_w12(a: int) -> int:
    """Return the inverse tangent approximation for parameter w = 12.
    Input:
        a: 12 bits unsigned integer, value range [0, 4095], fixed-point format ufix(12,12)
    Return:
        12 bits unsigned integer, fixed-point format ufix(12,14)
    """

    if not 0 <= a <= 4095:
        raise ValueError("a must be in the range [0, 4095]")

    a_flt = a / 4096
    z_flt = math.atan(a_flt) / math.pi
    z = round(z_flt * 16384)
    return z


@cache
def _w16_coefficients(segment: int) -> tuple[int, int]:
    """Return the Q2 base and linear slope for one equal-width segment."""

    x0 = segment / _W16_SEGMENTS
    x1 = (segment + 1) / _W16_SEGMENTS
    y0 = math.atan(x0) / math.pi * _W16_OUTPUT_SCALE
    y1 = math.atan(x1) / math.pi * _W16_OUTPUT_SCALE
    base = _round_positive(y0 * _W16_COEFF_SCALE)
    slope = _round_positive((y1 - y0) * _W16_COEFF_SCALE)
    return base, slope


def mfu_atan_w16(a: int) -> int:
    """Return the inverse tangent approximation for parameter w = 16.
    Input:
        a: 16 bits unsigned integer, value range [0, 65535], fixed-point format ufix(16,16)
    Return:
        16 bits unsigned integer, fixed-point format ufix(16,18)
    """

    if not 0 <= a <= 65535:
        raise ValueError("a must be in the range [0, 65535]")

    remainder = a & 0xFF
    base, slope = _w16_coefficients(a >> 8)
    numerator = (base << 8) + slope * remainder
    z = (numerator + (1 << 9)) >> 10
    return z


@cache
def _w20_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 endpoint, delta, and positive sag for one segment."""

    x0 = segment / _W20_SEGMENTS
    x1 = (segment + 1) / _W20_SEGMENTS
    xm = (x0 + x1) / 2.0
    y0 = math.atan(x0) / math.pi * _W20_OUTPUT_SCALE
    y1 = math.atan(x1) / math.pi * _W20_OUTPUT_SCALE
    ym = math.atan(xm) / math.pi * _W20_OUTPUT_SCALE
    base = _round_positive(y0 * _W20_COEFF_SCALE)
    delta = _round_positive((y1 - y0) * _W20_COEFF_SCALE)
    sag = _round_positive((ym - (y0 + y1) / 2.0) * _W20_COEFF_SCALE)
    return base, delta, sag


def mfu_atan_w20(a: int) -> int:
    """Return the inverse tangent approximation for parameter w = 20.
    Input:
        a: 20 bits unsigned integer, value range [0, 1048575], fixed-point format ufix(20,20)
    Return:
        20 bits unsigned integer, fixed-point format ufix(20,22)
    """

    if not 0 <= a <= 1048575:
        raise ValueError("a must be in the range [0, 1048575]")

    segment_width = 1 << 14
    remainder = a & (segment_width - 1)
    base, delta, sag = _w20_coefficients(a >> 14)
    denominator = 4 * segment_width * segment_width
    numerator = (
        base * segment_width * segment_width
        + delta * remainder * segment_width
        + 4 * sag * remainder * (segment_width - remainder)
    )
    z = (numerator + denominator // 2) // denominator
    return z


@cache
def _w24_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 endpoint, delta, and positive sag for one segment."""

    x0 = segment / _W24_SEGMENTS
    x1 = (segment + 1) / _W24_SEGMENTS
    xm = (x0 + x1) / 2.0
    y0 = math.atan(x0) / math.pi * _W24_OUTPUT_SCALE
    y1 = math.atan(x1) / math.pi * _W24_OUTPUT_SCALE
    ym = math.atan(xm) / math.pi * _W24_OUTPUT_SCALE
    base = _round_positive(y0 * _W24_COEFF_SCALE)
    delta = _round_positive((y1 - y0) * _W24_COEFF_SCALE)
    sag = _round_positive((ym - (y0 + y1) / 2.0) * _W24_COEFF_SCALE)
    return base, delta, sag


def mfu_atan_w24(a: int) -> int:
    """Return the inverse tangent approximation for parameter w = 24.
    Input:
        a: 24 bits unsigned integer, value range [0, 16777215], fixed-point format ufix(24,24)
    Return:
        24 bits unsigned integer, fixed-point format ufix(24,26)
    """

    if not 0 <= a <= 16777215:
        raise ValueError("a must be in the range [0, 16777215]")

    segment_width = 1 << 16
    remainder = a & (segment_width - 1)
    base, delta, sag = _w24_coefficients(a >> 16)
    denominator = 4 * segment_width * segment_width
    numerator = (
        base * segment_width * segment_width
        + delta * remainder * segment_width
        + 4 * sag * remainder * (segment_width - remainder)
    )
    z = (numerator + denominator // 2) // denominator
    return z
