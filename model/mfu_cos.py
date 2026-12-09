"""
Fixed-point reference model for the mfu_cos series RTL.
"""

import math

from mfu_sin import mfu_sin_w16, mfu_sin_w20, mfu_sin_w24


def mfu_cos_w4(a: int) -> int:
    """Return the cosine approximation corresponding to parameter w = 4.
    Input:
        a: 4 bits unsigned integer, value range [0, 15], fixed-point format ufix(4,3)
    Return:
        5 bits signed integer, fixed-point format sfix(5,3)
    """

    if not 0 <= a <= 15:
        raise ValueError("a must be in the range [0, 15]")

    a_flt = a / 8
    z_flt = math.cos(math.pi * a_flt)
    z = round(z_flt * 8)
    return z


def mfu_cos_w8(a: int) -> int:
    """Return the cosine approximation corresponding to parameter w = 8.
    Input:
        a: 8 bits unsigned integer, value range [0, 255], fixed-point format ufix(8,7)
    Return:
        9 bits signed integer, fixed-point format sfix(9,7)
    """

    if not 0 <= a <= 255:
        raise ValueError("a must be in the range [0, 255]")

    a_flt = a / 128
    z_flt = math.cos(math.pi * a_flt)
    z = round(z_flt * 128)
    return z


def mfu_cos_w12(a: int) -> int:
    """Return the cosine approximation corresponding to parameter w = 12.
    Input:
        a: 12 bits unsigned integer, value range [0, 4095], fixed-point format ufix(12,11)
    Return:
        13 bits signed integer, fixed-point format sfix(13,11)
    """

    if not 0 <= a <= 4095:
        raise ValueError("a must be in the range [0, 4095]")

    a_flt = a / 2048
    z_flt = math.cos(math.pi * a_flt)
    z = round(z_flt * 2048)
    return z


def mfu_cos_w16(a: int) -> int:
    """Return the cosine approximation corresponding to parameter w = 16.
    Input:
        a: 16 bits unsigned integer, value range [0, 65535], fixed-point format ufix(16,15)
    Return:
        17 bits signed integer, fixed-point format sfix(17,15)
    """

    if not 0 <= a <= 65535:
        raise ValueError("a must be in the range [0, 65535]")

    # cos(pi*a) = sin(pi*(a+1/2))
    a_new = (a + 16384) & 0xFFFF
    z = mfu_sin_w16(a_new)
    return z


def mfu_cos_w20(a: int) -> int:
    """Return the cosine approximation corresponding to parameter w = 20.
    Input:
        a: 20 bits unsigned integer, value range [0, 1048575], fixed-point format ufix(20,19)
    Return:
        21 bits signed integer, fixed-point format sfix(21,19)
    """

    if not 0 <= a <= 1048575:
        raise ValueError("a must be in the range [0, 1048575]")

    # cos(pi*a) = sin(pi*(a+1/2))
    a_new = (a + 262144) & 0xFFFFF
    z = mfu_sin_w20(a_new)
    return z


def mfu_cos_w24(a: int) -> int:
    """Return the cosine approximation corresponding to parameter w = 24.
    Input:
        a: 24 bits unsigned integer, value range [0, 16777215], fixed-point format ufix(24,23)
    Return:
        25 bits signed integer, fixed-point format sfix(25,23)
    """

    if not 0 <= a <= 16777215:
        raise ValueError("a must be in the range [0, 16777215]")

    # cos(pi*a) = sin(pi*(a+1/2))
    a_new = (a + 4194304) & 0xFFFFFF
    z = mfu_sin_w24(a_new)
    return z
