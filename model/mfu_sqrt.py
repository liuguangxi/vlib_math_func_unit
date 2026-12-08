"""
Fixed-point reference model for the mfu_sqrt series RTL.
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


def mfu_sqrt_w4(a: int) -> int:
    """Return the square root approximation corresponding to parameter w = 4.
    Input:
        a: 4 bits unsigned integer, value range [4, 15], fixed-point format ufix(4,4)
    Return:
        4 bits unsigned integer, fixed-point format ufix(4,4)
    """

    if not 4 <= a <= 15:
        raise ValueError("a must be in the range [4, 15]")

    a_flt = a / 16
    z_flt = math.sqrt(a_flt)
    z = round(z_flt * 16)
    return z


def mfu_sqrt_w8(a: int) -> int:
    """Return the square root approximation corresponding to parameter w = 8.
    Input:
        a: 8 bits unsigned integer, value range [64, 255], fixed-point format ufix(8,8)
    Return:
        8 bits unsigned integer, fixed-point format ufix(8,8)
    """

    if not 64 <= a <= 255:
        raise ValueError("a must be in the range [64, 255]")

    a_flt = a / 256
    z_flt = math.sqrt(a_flt)
    z = round(z_flt * 256)
    return z


def mfu_sqrt_w12(a: int) -> int:
    """Return the square root approximation corresponding to parameter w = 12.
    Input:
        a: 12 bits unsigned integer, value range [1024, 4095], fixed-point format ufix(12,12)
    Return:
        12 bits unsigned integer, fixed-point format ufix(12,12)
    """

    if not 1024 <= a <= 4095:
        raise ValueError("a must be in the range [1024, 4095]")

    a_flt = a / 4096
    z_flt = math.sqrt(a_flt)
    z = round(z_flt * 4096)
    return z


@cache
def _w16_coefficients(segment: int) -> tuple[int, int]:
    """Return the Q8 base and slope for one full-range 1/256 segment."""

    x0 = segment / _W16_SEGMENTS
    x1 = (segment + 1) / _W16_SEGMENTS
    y0 = math.sqrt(x0) * _W16_OUTPUT_SCALE
    y1 = math.sqrt(x1) * _W16_OUTPUT_SCALE
    base = _round_positive(y0 * _W16_COEFF_SCALE)
    slope = _round_positive((y1 - y0) * _W16_COEFF_SCALE)
    return base, slope


def mfu_sqrt_w16(a: int) -> int:
    """Return the square root approximation corresponding to parameter w = 16.
    Input:
        a: 16 bits unsigned integer, value range [16384, 65535], fixed-point format ufix(16,16)
    Return:
        16 bits unsigned integer, fixed-point format ufix(16,16)
    """

    if not 16384 <= a <= 65535:
        raise ValueError("a must be in the range [16384, 65535]")

    segment = a >> 8
    remainder = a & 0xFF
    base, slope = _w16_coefficients(segment)
    numerator = (base << 8) + (slope * remainder)
    z = (numerator + (1 << 9)) >> 10
    return z


@cache
def _w20_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 endpoint, delta, and midpoint-curvature coefficients."""

    x0 = segment / _W20_SEGMENTS
    x1 = (segment + 1) / _W20_SEGMENTS
    xm = (x0 + x1) / 2.0
    y0 = math.sqrt(x0) * _W20_OUTPUT_SCALE
    y1 = math.sqrt(x1) * _W20_OUTPUT_SCALE
    ym = math.sqrt(xm) * _W20_OUTPUT_SCALE
    scale = _W20_COEFF_SCALE
    base = _round_positive(y0 * scale)
    delta = _round_positive((y1 - y0) * scale)
    curve = _round_positive((ym - (y0 + y1) / 2.0) * scale)
    return base, delta, curve


def mfu_sqrt_w20(a: int) -> int:
    """Return the square root approximation corresponding to parameter w = 20.
    Input:
        a: 20 bits unsigned integer, value range [262144, 1048575], fixed-point format ufix(20,20)
    Return:
        20 bits unsigned integer, fixed-point format ufix(20,20)
    """

    if not 262144 <= a <= 1048575:
        raise ValueError("a must be in the range [262144, 1048575]")

    segment = a >> 14
    remainder = a & 0x3FFF
    base, delta, curve = _w20_coefficients(segment)
    width = 1 << 14
    numerator = (
        (base << (2 * 14))
        + (delta * remainder << 14)
        + (4 * curve * remainder * (width - remainder))
    )
    z = (numerator + (1 << (_W20_COEFF_FRAC_BITS + 27))) >> (_W20_COEFF_FRAC_BITS + 28)
    return z


@cache
def _w24_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 endpoint, delta, and midpoint-curvature coefficients."""

    x0 = segment / _W24_SEGMENTS
    x1 = (segment + 1) / _W24_SEGMENTS
    xm = (x0 + x1) / 2.0
    y0 = math.sqrt(x0) * _W24_OUTPUT_SCALE
    y1 = math.sqrt(x1) * _W24_OUTPUT_SCALE
    ym = math.sqrt(xm) * _W24_OUTPUT_SCALE
    scale = _W24_COEFF_SCALE
    base = _round_positive(y0 * scale)
    delta = _round_positive((y1 - y0) * scale)
    curve = _round_positive((ym - (y0 + y1) / 2.0) * scale)
    return base, delta, curve


def mfu_sqrt_w24(a: int) -> int:
    """Return the square root approximation corresponding to parameter w = 24.
    Input:
        a: 24 bits unsigned integer, value range [4194304, 16777215], fixed-point format ufix(24,24)
    Return:
        24 bits unsigned integer, fixed-point format ufix(24,24)
    """

    if not 4194304 <= a <= 16777215:
        raise ValueError("a must be in the range [4194304, 16777215]")

    segment = a >> 16
    remainder = a & 0xFFFF
    base, delta, curve = _w24_coefficients(segment)
    width = 1 << 16
    numerator = (
        (base << (2 * 16))
        + (delta * remainder << 16)
        + (4 * curve * remainder * (width - remainder))
    )
    z = (numerator + (1 << (_W24_COEFF_FRAC_BITS + 31))) >> (_W24_COEFF_FRAC_BITS + 32)
    return z
