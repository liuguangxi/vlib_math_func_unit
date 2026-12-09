"""
Fixed-point reference model for the mfu_invsqrt series RTL.
"""

import math
from functools import cache

"""Constants for w16"""
_W16_SEGMENTS = 1024
_W16_COEFF_FRAC_BITS = 1
_W16_COEFF_SCALE = 1 << _W16_COEFF_FRAC_BITS
_W16_OUTPUT_SCALE = 1 << 16

"""Constants for w20"""
_W20_SEGMENTS = 256
_W20_COEFF_FRAC_BITS = 1
_W20_COEFF_SCALE = 1 << _W20_COEFF_FRAC_BITS
_W20_OUTPUT_SCALE = 1 << 20

"""Constants for w24"""
_W24_SEGMENTS = 512
_W24_COEFF_FRAC_BITS = 2
_W24_COEFF_SCALE = 1 << _W24_COEFF_FRAC_BITS
_W24_OUTPUT_SCALE = 1 << 24


def _round_positive(value: float) -> int:
    """Round a non-negative value to the nearest integer, with ties upward."""

    return math.floor(value + 0.5)


def mfu_invsqrt_w4(a: int) -> int:
    """Return the reciprocal square root approximation corresponding to parameter w = 4.
    Input:
        a: 4 bits unsigned integer, value range [4, 15], fixed-point format ufix(4,4)
    Return:
        6 bits unsigned integer, fixed-point format ufix(6,4)
    """

    if not 4 <= a <= 15:
        raise ValueError("a must be in the range [4, 15]")

    a_flt = a / 16
    z_flt = 1 / math.sqrt(a_flt)
    z = round(z_flt * 16)
    return z


def mfu_invsqrt_w8(a: int) -> int:
    """Return the reciprocal square root approximation corresponding to parameter w = 8.
    Input:
        a: 8 bits unsigned integer, value range [64, 255], fixed-point format ufix(8,8)
    Return:
        10 bits unsigned integer, fixed-point format ufix(10,8)
    """

    if not 64 <= a <= 255:
        raise ValueError("a must be in the range [64, 255]")

    a_flt = a / 256
    z_flt = 1 / math.sqrt(a_flt)
    z = round(z_flt * 256)
    return z


def mfu_invsqrt_w12(a: int) -> int:
    """Return the reciprocal square root approximation corresponding to parameter w = 12.
    Input:
        a: 12 bits unsigned integer, value range [1024, 4095], fixed-point format ufix(12,12)
    Return:
        14 bits unsigned integer, fixed-point format ufix(14,12)
    """

    if not 1024 <= a <= 4095:
        raise ValueError("a must be in the range [1024, 4095]")

    a_flt = a / 4096
    z_flt = 1 / math.sqrt(a_flt)
    z = round(z_flt * 4096)
    return z


@cache
def _w16_coefficients(segment: int) -> tuple[int, int]:
    """Return Q1 base and endpoint drop for one 1/1024 segment."""

    x0 = segment / _W16_SEGMENTS
    x1 = (segment + 1) / _W16_SEGMENTS
    y0 = (1 / math.sqrt(x0)) * _W16_OUTPUT_SCALE
    y1 = (1 / math.sqrt(x1)) * _W16_OUTPUT_SCALE
    base = _round_positive(y0 * _W16_COEFF_SCALE)
    drop = _round_positive((y0 - y1) * _W16_COEFF_SCALE)
    return base, drop


def mfu_invsqrt_w16(a: int) -> int:
    """Return the reciprocal square root approximation corresponding to parameter w = 16.
    Input:
        a: 16 bits unsigned integer, value range [16384, 65535], fixed-point format ufix(16,16)
    Return:
        18 bits unsigned integer, fixed-point format ufix(18,16)
    """

    if not 16384 <= a <= 65535:
        raise ValueError("a must be in the range [16384, 65535]")

    segment = a >> 6
    remainder = a & 0x3F
    base, drop = _w16_coefficients(segment)
    numerator = (base << 6) - (drop * remainder)
    denominator = _W16_COEFF_SCALE << 6
    z = (numerator + (denominator >> 1)) // denominator
    return z


@cache
def _w20_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q1 endpoint and midpoint-curvature coefficients for w20."""

    x0 = segment / _W20_SEGMENTS
    x1 = (segment + 1) / _W20_SEGMENTS
    xm = (x0 + x1) / 2.0
    y0 = (1 / math.sqrt(x0)) * _W20_OUTPUT_SCALE
    y1 = (1 / math.sqrt(x1)) * _W20_OUTPUT_SCALE
    ym = (1 / math.sqrt(xm)) * _W20_OUTPUT_SCALE
    base = _round_positive(y0 * _W20_COEFF_SCALE)
    drop = _round_positive((y0 - y1) * _W20_COEFF_SCALE)
    curve = _round_positive(((y0 + y1) / 2.0 - ym) * _W20_COEFF_SCALE)
    return base, drop, curve


def mfu_invsqrt_w20(a: int) -> int:
    """Return the reciprocal square root approximation corresponding to parameter w = 20.
    Input:
        a: 20 bits unsigned integer, value range [262144, 1048575], fixed-point format ufix(20,20)
    Return:
        22 bits unsigned integer, fixed-point format ufix(22,20)
    """

    if not 262144 <= a <= 1048575:
        raise ValueError("a must be in the range [262144, 1048575]")

    remainder_width = 12
    interval = 1 << remainder_width
    segment = a >> remainder_width
    remainder = a & (interval - 1)
    base, drop, curve = _w20_coefficients(segment)
    numerator = (
        (base << (2 * remainder_width))
        - ((drop * remainder) << remainder_width)
        - (4 * curve * remainder * (interval - remainder))
    )
    denominator = _W20_COEFF_SCALE << (2 * remainder_width)
    z =  (numerator + (denominator >> 1)) // denominator
    return z


@cache
def _w24_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 endpoint and midpoint-curvature coefficients for w24."""

    x0 = segment / _W24_SEGMENTS
    x1 = (segment + 1) / _W24_SEGMENTS
    xm = (x0 + x1) / 2.0
    y0 = (1 / math.sqrt(x0)) * _W24_OUTPUT_SCALE
    y1 = (1 / math.sqrt(x1)) * _W24_OUTPUT_SCALE
    ym = (1 / math.sqrt(xm)) * _W24_OUTPUT_SCALE
    base = _round_positive(y0 * _W24_COEFF_SCALE)
    drop = _round_positive((y0 - y1) * _W24_COEFF_SCALE)
    curve = _round_positive(((y0 + y1) / 2.0 - ym) * _W24_COEFF_SCALE)
    return base, drop, curve


def mfu_invsqrt_w24(a: int) -> int:
    """Return the reciprocal square root approximation corresponding to parameter w = 24.
    Input:
        a: 24 bits unsigned integer, value range [4194304, 16777215], fixed-point format ufix(24,24)
    Return:
        26 bits unsigned integer, fixed-point format ufix(26,24)
    """

    if not 4194304 <= a <= 16777215:
        raise ValueError("a must be in the range [4194304, 16777215]")

    remainder_width = 15
    interval = 1 << remainder_width
    segment = a >> remainder_width
    remainder = a & (interval - 1)
    base, drop, curve = _w24_coefficients(segment)
    numerator = (
        (base << (2 * remainder_width))
        - ((drop * remainder) << remainder_width)
        - (4 * curve * remainder * (interval - remainder))
    )
    denominator = _W24_COEFF_SCALE << (2 * remainder_width)
    z = (numerator + (denominator >> 1)) // denominator
    return z
