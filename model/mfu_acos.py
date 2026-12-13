"""
Fixed-point reference model for the mfu_acos series RTL.
"""

import math

from mfu_asin import mfu_asin_w16, mfu_asin_w20


def mfu_acos_w4(a: int) -> int:
    """Return the inverse cosine approximation for parameter w = 4.
    Input:
        a: 4 bits unsigned integer, value range [0, 15], fixed-point format ufix(4,4)
    Return:
        5 bits unsigned integer, fixed-point format ufix(5,5)
    """

    if not 0 <= a <= 15:
        raise ValueError("a must be in the range [0, 15]")

    a_flt = a / 16
    z_flt = math.acos(a_flt) / math.pi
    z = round(z_flt * 32)
    return z


def mfu_acos_w8(a: int) -> int:
    """Return the inverse cosine approximation for parameter w = 8.
    Input:
        a: 8 bits unsigned integer, value range [0, 255], fixed-point format ufix(8,8)
    Return:
        9 bits unsigned integer, fixed-point format ufix(9,9)
    """

    if not 0 <= a <= 255:
        raise ValueError("a must be in the range [0, 255]")

    a_flt = a / 256
    z_flt = math.acos(a_flt) / math.pi
    z = round(z_flt * 512)
    return z


def mfu_acos_w12(a: int) -> int:
    """Return the inverse cosine approximation for parameter w = 12.
    Input:
        a: 12 bits unsigned integer, value range [0, 4095], fixed-point format ufix(12,12)
    Return:
        13 bits unsigned integer, fixed-point format ufix(13,13)
    """

    if not 0 <= a <= 4095:
        raise ValueError("a must be in the range [0, 4095]")

    a_flt = a / 4096
    z_flt = math.acos(a_flt) / math.pi
    z = round(z_flt * 8192)
    return z


def mfu_acos_w16(a: int) -> int:
    """Return the inverse cosine approximation for parameter w = 16.
    Input:
        a: 16 bits unsigned integer, value range [0, 65535], fixed-point format ufix(16,16)
    Return:
        17 bits unsigned integer, fixed-point format ufix(17,17)
    """

    if not 0 <= a <= 65535:
        raise ValueError("a must be in the range [0, 65535]")

    # acos(a)/pi = 1/2 - asin(a)/pi
    z_asin = mfu_asin_w16(a)
    z = 65536 - z_asin
    return z


def mfu_acos_w20(a: int) -> int:
    """Return the inverse cosine approximation for parameter w = 20.
    Input:
        a: 20 bits unsigned integer, value range [0, 1048575], fixed-point format ufix(20,20)
    Return:
        21 bits unsigned integer, fixed-point format ufix(21,21)
    """

    if not 0 <= a <= 1048575:
        raise ValueError("a must be in the range [0, 1048575]")

    # acos(a)/pi = 1/2 - asin(a)/pi
    z_asin = mfu_asin_w20(a)
    z = 1048576 - z_asin
    return z
