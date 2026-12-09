"""
Fixed-point reference model for the mfu_sin series RTL.
"""

import math
from functools import cache

"""Constants for w16"""
_W16_SEGMENTS = 256
_W16_COEFF_FRAC_BITS = 1
_W16_OUTPUT_SCALE = 1 << 15

"""Constants for w20"""
_W20_SEGMENTS = 64
_W20_COEFF_FRAC_BITS = 2
_W20_OUTPUT_SCALE = 1 << 19

"""Constants for w24"""
_W24_SEGMENTS = 256
_W24_COEFF_FRAC_BITS = 2
_W24_OUTPUT_SCALE = 1 << 23


def _round_positive(value: float) -> int:
    """Round a non-negative value to the nearest integer, with ties upward."""

    return math.floor(value + 0.5)


def _fold_phase(a: int, width: int) -> tuple[bool, int]:
    """Fold a full-period input onto the non-negative quarter-wave interval."""

    sign = bool(a & (1 << (width - 1)))
    phase = a & ((1 << (width - 1)) - 1)
    quarter = 1 << (width - 2)
    folded = phase if phase <= quarter else (1 << (width - 1)) - phase
    return sign, folded


def mfu_sin_w4(a: int) -> int:
    """Return the sine approximation corresponding to parameter w = 4.
    Input:
        a: 4 bits unsigned integer, value range [0, 15], fixed-point format ufix(4,3)
    Return:
        5 bits signed integer, fixed-point format sfix(5,3)
    """

    if not 0 <= a <= 15:
        raise ValueError("a must be in the range [0, 15]")

    a_flt = a / 8
    z_flt = math.sin(math.pi * a_flt)
    z = round(z_flt * 8)
    return z


def mfu_sin_w8(a: int) -> int:
    """Return the sine approximation corresponding to parameter w = 8.
    Input:
        a: 8 bits unsigned integer, value range [0, 255], fixed-point format ufix(8,7)
    Return:
        9 bits signed integer, fixed-point format sfix(9,7)
    """

    if not 0 <= a <= 255:
        raise ValueError("a must be in the range [0, 255]")

    a_flt = a / 128
    z_flt = math.sin(math.pi * a_flt)
    z = round(z_flt * 128)
    return z


def mfu_sin_w12(a: int) -> int:
    """Return the sine approximation corresponding to parameter w = 12.
    Input:
        a: 12 bits unsigned integer, value range [0, 4095], fixed-point format ufix(12,11)
    Return:
        13 bits signed integer, fixed-point format sfix(13,11)
    """

    if not 0 <= a <= 4095:
        raise ValueError("a must be in the range [0, 4095]")

    a_flt = a / 2048
    z_flt = math.sin(math.pi * a_flt)
    z = round(z_flt * 2048)
    return z


@cache
def _w16_coefficients(segment: int) -> tuple[int, int]:
    """Return Q1 base and endpoint delta for one of 256 linear segments."""

    scale = 1 << _W16_COEFF_FRAC_BITS
    x0 = segment / _W16_SEGMENTS
    x1 = (segment + 1) / _W16_SEGMENTS
    y0 = math.sin(math.pi * x0 / 2) * _W16_OUTPUT_SCALE
    y1 = math.sin(math.pi * x1 / 2) * _W16_OUTPUT_SCALE
    return _round_positive(y0 * scale), _round_positive((y1 - y0) * scale)


def mfu_sin_w16(a: int) -> int:
    """Return the sine approximation corresponding to parameter w = 16.
    Input:
        a: 16 bits unsigned integer, value range [0, 65535], fixed-point format ufix(16,15)
    Return:
        17 bits signed integer, fixed-point format sfix(17,15)
    """

    if not 0 <= a <= 65535:
        raise ValueError("a must be in the range [0, 65535]")

    sign, folded = _fold_phase(a, 16)
    if folded == (1 << 14):
        return -(1 << 15) if sign else (1 << 15)

    segment = folded >> 6
    remainder = folded & 0x3F
    base, delta = _w16_coefficients(segment)
    numerator = (base << 6) + delta * remainder
    magnitude = (numerator + (1 << 6)) >> 7
    z = -magnitude if sign else magnitude
    return z


@cache
def _w20_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q1 endpoint/midpoint coefficients for one quadratic segment."""

    scale = 1 << _W20_COEFF_FRAC_BITS
    x0 = segment / (2 * _W20_SEGMENTS)
    x1 = (segment + 1) / (2 * _W20_SEGMENTS)
    xm = (x0 + x1) / 2
    y0 = math.sin(math.pi * x0) * _W20_OUTPUT_SCALE
    y1 = math.sin(math.pi * x1) * _W20_OUTPUT_SCALE
    ym = math.sin(math.pi * xm) * _W20_OUTPUT_SCALE
    base = _round_positive(y0 * scale)
    delta = _round_positive((y1 - y0) * scale)
    curve = _round_positive((ym - (y0 + y1) / 2) * scale)
    return base, delta, curve


def mfu_sin_w20(a: int) -> int:
    """Return the sine approximation corresponding to parameter w = 20.
    Input:
        a: 20 bits unsigned integer, value range [0, 1048575], fixed-point format ufix(20,19)
    Return:
        21 bits signed integer, fixed-point format sfix(21,19)
    """

    if not 0 <= a <= 1048575:
        raise ValueError("a must be in the range [0, 1048575]")

    sign, folded = _fold_phase(a, 20)
    if folded == (1 << 18):
        return -(1 << 19) if sign else (1 << 19)

    segment = folded >> 12
    remainder = folded & 0xFFF
    base, delta, curve = _w20_coefficients(segment)
    width = 1 << 12
    denominator = width * width * (1 << _W20_COEFF_FRAC_BITS)
    numerator = (
        base * width * width
        + delta * remainder * width
        + 4 * curve * remainder * (width - remainder)
    )
    magnitude = (numerator + denominator // 2) // denominator
    z = -magnitude if sign else magnitude
    return z


@cache
def _w24_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 endpoint/midpoint coefficients for one quadratic segment."""

    scale = 1 << _W24_COEFF_FRAC_BITS
    x0 = segment / (2 * _W24_SEGMENTS)
    x1 = (segment + 1) / (2 * _W24_SEGMENTS)
    xm = (x0 + x1) / 2
    y0 = math.sin(math.pi * x0) * _W24_OUTPUT_SCALE
    y1 = math.sin(math.pi * x1) * _W24_OUTPUT_SCALE
    ym = math.sin(math.pi * xm) * _W24_OUTPUT_SCALE
    base = _round_positive(y0 * scale)
    delta = _round_positive((y1 - y0) * scale)
    curve = _round_positive((ym - (y0 + y1) / 2) * scale)
    return base, delta, curve


def mfu_sin_w24(a: int) -> int:
    """Return the sine approximation corresponding to parameter w = 24.
    Input:
        a: 24 bits unsigned integer, value range [0, 16777215], fixed-point format ufix(24,23)
    Return:
        25 bits signed integer, fixed-point format sfix(25,23)
    """

    if not 0 <= a <= 16777215:
        raise ValueError("a must be in the range [0, 16777215]")

    sign, folded = _fold_phase(a, 24)
    if folded == (1 << 22):
        return -(1 << 23) if sign else (1 << 23)

    segment = folded >> 14
    remainder = folded & 0x3FFF
    base, delta, curve = _w24_coefficients(segment)
    width = 1 << 14
    denominator = width * width * (1 << _W24_COEFF_FRAC_BITS)
    numerator = (
        base * width * width
        + delta * remainder * width
        + 4 * curve * remainder * (width - remainder)
    )
    magnitude = (numerator + denominator // 2) // denominator
    z = -magnitude if sign else magnitude
    return z
