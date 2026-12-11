"""
Fixed-point reference model for the mfu_tanh series RTL.
"""

import math
from functools import cache

"""Constants for w16."""
_W16_SEGMENTS = 512
_W16_OUTPUT_FRAC_BITS = 16
_W16_COEFF_FRAC_BITS = 2
_W16_COEFF_SCALE = 1 << _W16_COEFF_FRAC_BITS

"""Constants for w20."""
_W20_SEGMENTS = 256
_W20_OUTPUT_FRAC_BITS = 20
_W20_COEFF_FRAC_BITS = 2
_W20_COEFF_SCALE = 1 << _W20_COEFF_FRAC_BITS

"""Constants for w24."""
_W24_SEGMENTS = 1024
_W24_OUTPUT_FRAC_BITS = 24
_W24_COEFF_FRAC_BITS = 2
_W24_COEFF_SCALE = 1 << _W24_COEFF_FRAC_BITS


def _round_positive(value: float) -> int:
    """Round a non-negative value to the nearest integer, with ties upward."""

    return math.floor(value + 0.5)


def mfu_tanh_w4(a: int) -> int:
    """Return the hyperbolic tangent approximation for parameter w = 4.
    Input:
        a: 4 bits unsigned integer, value range [0, 15], fixed-point format ufix(4,2)
    Return:
        5 bits unsigned integer, fixed-point format ufix(5,4)
    """

    if not 0 <= a <= 15:
        raise ValueError("a must be in the range [0, 15]")

    a_flt = a / 4
    z_flt = math.tanh(a_flt)
    z = round(z_flt * 16)
    return z


def mfu_tanh_w8(a: int) -> int:
    """Return the hyperbolic tangent approximation for parameter w = 8.
    Input:
        a: 8 bits unsigned integer, value range [0, 255], fixed-point format ufix(8,6)
    Return:
        9 bits unsigned integer, fixed-point format ufix(9,8)
    """

    if not 0 <= a <= 255:
        raise ValueError("a must be in the range [0, 255]")

    a_flt = a / 64
    z_flt = math.tanh(a_flt)
    z = round(z_flt * 256)
    return z


def mfu_tanh_w12(a: int) -> int:
    """Return the hyperbolic tangent approximation for parameter w = 12.
    Input:
        a: 12 bits unsigned integer, value range [0, 4095], fixed-point format ufix(12,10)
    Return:
        12 bits unsigned integer, fixed-point format ufix(12,12)
    """

    if not 0 <= a <= 4095:
        raise ValueError("a must be in the range [0, 4095]")

    a_flt = a / 1024
    z_flt = math.tanh(a_flt)
    z = round(z_flt * 4096)
    return z


@cache
def _w16_coefficients(segment: int) -> tuple[int, int]:
    """Return minimax Q2 base and linear slope coefficients."""

    x0 = 4.0 * segment / _W16_SEGMENTS
    x1 = 4.0 * (segment + 1) / _W16_SEGMENTS
    y0 = math.tanh(x0) * (1 << _W16_OUTPUT_FRAC_BITS)
    y1 = math.tanh(x1) * (1 << _W16_OUTPUT_FRAC_BITS)
    normalized_slope = (y1 - y0) / ((x1 - x0) * (1 << _W16_OUTPUT_FRAC_BITS))
    extremum = math.acosh(1.0 / math.sqrt(normalized_slope))
    if x0 < extremum < x1:
        max_error = (math.tanh(extremum) - (y0 + (y1 - y0) * (extremum - x0) / (x1 - x0))
                     / (1 << _W16_OUTPUT_FRAC_BITS)) * (1 << _W16_OUTPUT_FRAC_BITS)
    else:
        max_error = 0.0
    base = _round_positive((y0 + (max_error / 2.0)) * _W16_COEFF_SCALE)
    slope = _round_positive((y1 - y0) * _W16_COEFF_SCALE)
    return base, slope


def mfu_tanh_w16(a: int) -> int:
    """Return the hyperbolic tangent approximation for parameter w = 16.
    Input:
        a: 16 bits unsigned integer, value range [0, 65535], fixed-point format ufix(16,14)
    Return:
        16 bits unsigned integer, fixed-point format ufix(16,16)
    """

    if not 0 <= a <= 65535:
        raise ValueError("a must be in the range [0, 65535]")

    segment = a >> 7
    remainder = a & 0x7F
    base, slope = _w16_coefficients(segment)
    numerator = (base << 7) + (slope * remainder)
    z = (numerator + (1 << 8)) >> 9
    return z


@cache
def _w20_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 endpoint and midpoint quadratic coefficients."""

    x0 = 4.0 * segment / _W20_SEGMENTS
    x1 = 4.0 * (segment + 1) / _W20_SEGMENTS
    xm = (x0 + x1) / 2.0
    y0 = math.tanh(x0) * (1 << _W20_OUTPUT_FRAC_BITS)
    y1 = math.tanh(x1) * (1 << _W20_OUTPUT_FRAC_BITS)
    ym = math.tanh(xm) * (1 << _W20_OUTPUT_FRAC_BITS)
    scale = _W20_COEFF_SCALE
    base = _round_positive(y0 * scale)
    delta = _round_positive((y1 - y0) * scale)
    curve = _round_positive((ym - (y0 + y1) / 2.0) * scale)
    return base, delta, curve


def mfu_tanh_w20(a: int) -> int:
    """Return the hyperbolic tangent approximation for parameter w = 20.
    Input:
        a: 20 bits unsigned integer, value range [0, 1048575], fixed-point format ufix(20,18)
    Return:
        20 bits unsigned integer, fixed-point format ufix(20,20)
    """

    if not 0 <= a <= 1048575:
        raise ValueError("a must be in the range [0, 1048575]")

    segment = a >> 12
    remainder = a & 0xFFF
    base, delta, curve = _w20_coefficients(segment)
    width = 1 << 12
    denominator = width * width * 4
    numerator = (base * width * width) + (delta * remainder * width)
    numerator += 4 * curve * remainder * (width - remainder)
    z = (numerator + (denominator // 2)) // denominator
    return z


@cache
def _w24_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 endpoint and midpoint quadratic coefficients."""

    x0 = 4.0 * segment / _W24_SEGMENTS
    x1 = 4.0 * (segment + 1) / _W24_SEGMENTS
    xm = (x0 + x1) / 2.0
    y0 = math.tanh(x0) * (1 << _W24_OUTPUT_FRAC_BITS)
    y1 = math.tanh(x1) * (1 << _W24_OUTPUT_FRAC_BITS)
    ym = math.tanh(xm) * (1 << _W24_OUTPUT_FRAC_BITS)
    scale = _W24_COEFF_SCALE
    base = _round_positive(y0 * scale)
    delta = _round_positive((y1 - y0) * scale)
    curve = _round_positive((ym - (y0 + y1) / 2.0) * scale)
    return base, delta, curve


def mfu_tanh_w24(a: int) -> int:
    """Return the hyperbolic tangent approximation for parameter w = 24.
    Input:
        a: 24 bits unsigned integer, value range [0, 16777215], fixed-point format ufix(24,22)
    Return:
        24 bits unsigned integer, fixed-point format ufix(24,24)
    """

    if not 0 <= a <= 16777215:
        raise ValueError("a must be in the range [0, 16777215]")

    segment = a >> 14
    remainder = a & 0x3FFF
    base, delta, curve = _w24_coefficients(segment)
    width = 1 << 14
    denominator = width * width * 4
    numerator = (base * width * width) + (delta * remainder * width)
    numerator += 4 * curve * remainder * (width - remainder)
    z =  (numerator + (denominator // 2)) // denominator
    return z
