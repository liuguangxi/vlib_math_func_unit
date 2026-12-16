"""
Fixed-point reference model for the mfu_atan2 series RTL.
"""

import math


def mfu_atan2_w4(y: int, x: int) -> int:
    """Return the four quadrant inverse tangent approximation for parameter w = 4.
    Input:
        y: 4 bits signed integer, value range [-8, 7], fixed-point format sfix(4,3)
        x: 4 bits signed integer, value range [-8, 7], fixed-point format sfix(4,3)
    Return:
        4 bits unsigned integer, fixed-point format ufix(4,3)
    """

    if not -8 <= y <= 7:
        raise ValueError("y must be in the range [-8, 7]")
    if not -8 <= x <= 7:
        raise ValueError("x must be in the range [-8, 7]")

    y_flt = y / 8
    x_flt = x / 8
    z_flt = math.atan2(y_flt, x_flt) / math.pi
    z = round(z_flt * 8)
    if z < 0: z += 16
    return z


def mfu_atan2_w8(y: int, x: int) -> int:
    """Return the four quadrant inverse tangent approximation for parameter w = 8.
    Input:
        y: 8 bits signed integer, value range [-128, 127], fixed-point format sfix(8,7)
        x: 8 bits signed integer, value range [-128, 127], fixed-point format sfix(8,7)
    Return:
        8 bits unsigned integer, fixed-point format ufix(8,7)
    """

    if not -128 <= y <= 127:
        raise ValueError("y must be in the range [-128, 127]")
    if not -128 <= x <= 127:
        raise ValueError("x must be in the range [-128, 127]")

    frac_bits = 11
    x_value = x << 7
    y_value = y << 7
    angle = 0
    if x < 0:
        angle = (1 << frac_bits)
        x_value = -x_value
        y_value = -y_value

    angle_steps = (512, 302, 160, 81, 41, 20, 10, 5)
    for index, angle_step in enumerate(angle_steps):
        x_shift = x_value >> index
        y_shift = y_value >> index
        if y_value >= 0:
            x_value += y_shift
            y_value -= x_shift
            angle += angle_step
        else:
            x_value -= y_shift
            y_value += x_shift
            angle -= angle_step

    rounded = (angle + (1 << 3)) >> 4
    z = 0 if (x == 0 and y == 0) else rounded & 0xFF
    return z


def mfu_atan2_w12(y: int, x: int) -> int:
    """Return the four quadrant inverse tangent approximation for parameter w = 12.
    Input:
        y: 12 bits signed integer, value range [-2048, 2047], fixed-point format sfix(12,11)
        x: 12 bits signed integer, value range [-2048, 2047], fixed-point format sfix(12,11)
    Return:
        12 bits unsigned integer, fixed-point format ufix(12,11)
    """

    if not -2048 <= y <= 2047:
        raise ValueError("y must be in the range [-2048, 2047]")
    if not -2048 <= x <= 2047:
        raise ValueError("x must be in the range [-2048, 2047]")

    frac_bits = 15
    x_value = x << 11
    y_value = y << 11
    angle = 0
    if x < 0:
        angle = 1 << frac_bits
        x_value = -x_value
        y_value = -y_value

    angle_steps = (8192, 4836, 2555, 1297, 651, 326, 163, 81, 41, 20, 10, 5)
    for index, angle_step in enumerate(angle_steps):
        x_shift = x_value >> index
        y_shift = y_value >> index
        if y_value >= 0:
            x_value += y_shift
            y_value -= x_shift
            angle += angle_step
        else:
            x_value -= y_shift
            y_value += x_shift
            angle -= angle_step

    rounded = (angle + (1 << 3)) >> 4
    z = 0 if (x == 0 and y == 0) else rounded & 0xFFF
    return z
