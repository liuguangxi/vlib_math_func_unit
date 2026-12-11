"""
Fixed-point reference model for the mfu_sigmoid series RTL.
"""

import math
from functools import cache

"""Constants for w16."""
_W16_SEGMENTS = 256
_W16_INPUT_FRAC_BITS = 13
_W16_OUTPUT_FRAC_BITS = 16
_W16_COEFF_FRAC_BITS = 3
_W16_COEFF_SCALE = 1 << _W16_COEFF_FRAC_BITS

"""Constants for w20."""
_W20_SEGMENTS = 256
_W20_INPUT_FRAC_BITS = 17
_W20_OUTPUT_FRAC_BITS = 20
_W20_COEFF_FRAC_BITS = 2
_W20_COEFF_SCALE = 1 << _W20_COEFF_FRAC_BITS

"""Constants for w24."""
_W24_SEGMENTS = 512
_W24_INPUT_FRAC_BITS = 21
_W24_OUTPUT_FRAC_BITS = 24
_W24_COEFF_FRAC_BITS = 2
_W24_COEFF_SCALE = 1 << _W24_COEFF_FRAC_BITS


def _round_positive(value: float) -> int:
    """Round a non-negative value to the nearest integer, with ties upward."""

    return math.floor(value + 0.5)


def mfu_sigmoid_w4(a: int) -> int:
    """Return the sigmoid approximation for parameter w = 4.
    Input:
        a: 4 bits unsigned integer, value range [0, 15], fixed-point format ufix(4,1)
    Return:
        5 bits unsigned integer, fixed-point format ufix(5,4)
    """

    if not 0 <= a <= 15:
        raise ValueError("a must be in the range [0, 15]")

    a_flt = a / 2
    z_flt = 1 / (1 + math.exp(-a_flt))
    z = round(z_flt * 16)
    return z


def mfu_sigmoid_w8(a: int) -> int:
    """Return the sigmoid approximation for parameter w = 8.
    Input:
        a: 8 bits unsigned integer, value range [0, 255], fixed-point format ufix(8,5)
    Return:
        9 bits unsigned integer, fixed-point format ufix(9,8)
    """

    if not 0 <= a <= 255:
        raise ValueError("a must be in the range [0, 255]")

    a_flt = a / 32
    z_flt = 1 / (1 + math.exp(-a_flt))
    z = round(z_flt * 256)
    return z


def mfu_sigmoid_w12(a: int) -> int:
    """Return the sigmoid approximation for parameter w = 12.
    Input:
        a: 12 bits unsigned integer, value range [0, 4095], fixed-point format ufix(12,9)
    Return:
        12 bits unsigned integer, fixed-point format ufix(12,12)
    """

    if not 0 <= a <= 4095:
        raise ValueError("a must be in the range [0, 4095]")

    a_flt = a / 512
    z_flt = 1 / (1 + math.exp(-a_flt))
    z = round(z_flt * 4096)
    return z


@cache
def _w16_coefficients(segment: int) -> tuple[int, int]:
    """Return Q3 minimax linear base and slope coefficients for one segment."""

    width = (8 << _W16_INPUT_FRAC_BITS) // _W16_SEGMENTS
    output_scale = 1 << _W16_OUTPUT_FRAC_BITS
    x0 = segment * width / (1 << _W16_INPUT_FRAC_BITS)
    y0 = output_scale / (1 + math.exp(-x0))
    y1 = output_scale / (1 + math.exp(-(x0 + width / (1 << _W16_INPUT_FRAC_BITS))))
    slope = (y1 - y0) / width
    residuals = []
    for remainder in range(width + 1):
        x = x0 + remainder / (1 << _W16_INPUT_FRAC_BITS)
        ideal = output_scale / (1 + math.exp(-x))
        residuals.append(ideal - (y0 + slope * remainder))

    base = _round_positive((y0 + (min(residuals) + max(residuals)) / 2.0) * _W16_COEFF_SCALE)
    slope = _round_positive((y1 - y0) * _W16_COEFF_SCALE)
    return base, slope


def mfu_sigmoid_w16(a: int) -> int:
    """Return the sigmoid approximation for parameter w = 16.
    Input:
        a: 16 bits unsigned integer, value range [0, 65535], fixed-point format ufix(16,13)
    Return:
        16 bits unsigned integer, fixed-point format ufix(16,16)
    """

    if not 0 <= a <= 65535:
        raise ValueError("a must be in the range [0, 65535]")

    width = (8 << _W16_INPUT_FRAC_BITS) // _W16_SEGMENTS
    segment = a >> 8
    remainder = a & (width - 1)
    base, delta = _w16_coefficients(segment)
    denominator = width * _W16_COEFF_SCALE
    numerator = base * width + delta * remainder + (denominator // 2)
    z = numerator // denominator
    return z


@cache
def _w20_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 endpoint and midpoint quadratic coefficients."""

    width = (8 << _W20_INPUT_FRAC_BITS) // _W20_SEGMENTS
    output_scale = 1 << _W20_OUTPUT_FRAC_BITS
    x0 = segment * width / (1 << _W20_INPUT_FRAC_BITS)
    x1 = x0 + width / (1 << _W20_INPUT_FRAC_BITS)
    y0 = output_scale / (1 + math.exp(-x0))
    y1 = output_scale / (1 + math.exp(-x1))
    ym = output_scale / (1 + math.exp(-((x0 + x1) / 2)))
    base = _round_positive(y0 * _W20_COEFF_SCALE)
    delta = _round_positive((y1 - y0) * _W20_COEFF_SCALE)
    curve = _round_positive((ym - (y0 + y1) / 2.0) * _W20_COEFF_SCALE)
    return base, delta, curve


def mfu_sigmoid_w20(a: int) -> int:
    """Return the sigmoid approximation for parameter w = 20.
    Input:
        a: 20 bits unsigned integer, value range [0, 1048575], fixed-point format ufix(20,17)
    Return:
        20 bits unsigned integer, fixed-point format ufix(20,20)
    """

    if not 0 <= a <= 1048575:
        raise ValueError("a must be in the range [0, 1048575]")

    width = (8 << _W20_INPUT_FRAC_BITS) // _W20_SEGMENTS
    segment = a >> 12
    remainder = a & (width - 1)
    base, delta, curve = _w20_coefficients(segment)
    denominator = 4 * width * width * _W20_COEFF_SCALE
    numerator = base * 4 * width * width
    numerator += delta * remainder * 4 * width
    numerator += 16 * curve * remainder * (width - remainder)
    z = (numerator + (denominator // 2)) // denominator
    return z


@cache
def _w24_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 endpoint and midpoint quadratic coefficients."""

    width = (8 << _W24_INPUT_FRAC_BITS) // _W24_SEGMENTS
    output_scale = 1 << _W24_OUTPUT_FRAC_BITS
    x0 = segment * width / (1 << _W24_INPUT_FRAC_BITS)
    x1 = x0 + width / (1 << _W24_INPUT_FRAC_BITS)
    y0 = output_scale / (1 + math.exp(-x0))
    y1 = output_scale / (1 + math.exp(-x1))
    ym = output_scale / (1 + math.exp(-((x0 + x1) / 2)))
    base = _round_positive(y0 * _W24_COEFF_SCALE)
    delta = _round_positive((y1 - y0) * _W24_COEFF_SCALE)
    curve = _round_positive((ym - (y0 + y1) / 2.0) * _W24_COEFF_SCALE)
    return base, delta, curve


def mfu_sigmoid_w24(a: int) -> int:
    """Return the sigmoid approximation for parameter w = 24.
    Input:
        a: 24 bits unsigned integer, value range [0, 16777215], fixed-point format ufix(24,21)
    Return:
        24 bits unsigned integer, fixed-point format ufix(24,24)
    """

    if not 0 <= a <= 16777215:
        raise ValueError("a must be in the range [0, 16777215]")

    width = (8 << _W24_INPUT_FRAC_BITS) // _W24_SEGMENTS
    segment = a >> 15
    remainder = a & (width - 1)
    base, delta, curve = _w24_coefficients(segment)
    denominator = 4 * width * width * _W24_COEFF_SCALE
    numerator = base * 4 * width * width
    numerator += delta * remainder * 4 * width
    numerator += 16 * curve * remainder * (width - remainder)
    z = (numerator + (denominator // 2)) // denominator
    return z
