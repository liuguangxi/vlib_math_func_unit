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
    angle = 0
    if x < 0:
        angle = 1 << frac_bits
        x = -x
        y = -y

    for _ in range(7):
        if x >= 64 or y < -64 or y >= 64:
            break
        x <<= 1
        y <<= 1

    x_value = x << 2
    y_value = y << 2

    angle_steps = (512, 302, 160, 81, 41, 20, 10, 5)
    for index, angle_step in enumerate(angle_steps):
        x_shift = x_value >> index
        y_shift = y_value >> index
        d = 1 if y_value >= 0 else -1
        if index <= 2: x_value += d * y_shift
        if index <= 6: y_value -= d * x_shift
        angle += d * angle_step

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
    angle = 0
    if x < 0:
        angle = 1 << frac_bits
        x = -x
        y = -y

    for _ in range(11):
        if x >= 1024 or y < -1024 or y >= 1024:
            break
        x <<= 1
        y <<= 1

    x_value = x << 3
    y_value = y << 3

    angle_steps = (8192, 4836, 2555, 1297, 651, 326, 163, 81, 41, 20, 10, 5)
    for index, angle_step in enumerate(angle_steps):
        x_shift = x_value >> index
        y_shift = y_value >> index
        d = 1 if y_value >= 0 else -1
        if index <= 4: x_value += d * y_shift
        if index <= 10: y_value -= d * x_shift
        angle += d * angle_step

    rounded = (angle + (1 << 3)) >> 4
    z = 0 if (x == 0 and y == 0) else rounded & 0xFFF
    return z


def mfu_atan2_w16(y: int, x: int) -> int:
    """Return the four quadrant inverse tangent approximation for parameter w = 16.
    Input:
        y: 16 bits signed integer, value range [-32768, 32767], fixed-point format sfix(16,15)
        x: 16 bits signed integer, value range [-32768, 32767], fixed-point format sfix(16,15)
    Return:
        16 bits unsigned integer, fixed-point format ufix(16,15)
    """

    if not -32768 <= y <= 32767:
        raise ValueError("y must be in the range [-32768, 32767]")
    if not -32768 <= x <= 32767:
        raise ValueError("x must be in the range [-32768, 32767]")

    frac_bits = 20
    angle = 0
    if x < 0:
        angle = 1 << frac_bits
        x = -x
        y = -y

    for _ in range(15):
        if x >= 16384 or y < -16384 or y >= 16384:
            break
        x <<= 1
        y <<= 1

    x_value = x << 4
    y_value = y << 4

    angle_steps = (262144, 154753, 81767, 41506, 20834, 10427, 5215, 2608,
                   1304, 652, 326, 163, 81, 41, 20, 10)
    for index, angle_step in enumerate(angle_steps):
        x_shift = x_value >> index
        y_shift = y_value >> index
        d = 1 if y_value >= 0 else -1
        if index <= 6: x_value += d * y_shift
        if index <= 14: y_value -= d * x_shift
        angle += d * angle_step

    rounded = (angle + (1 << 4)) >> 5
    z = 0 if (x == 0 and y == 0) else rounded & 0xFFFF
    return z
