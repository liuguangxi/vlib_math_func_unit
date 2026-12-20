"""
Error range test for mfu_atan2 module.
"""

import math
import random

from mfu_atan2 import *

MAX_ERROR_ULP = 1.0


def check_mfu_atan2_w4() -> None:
    """Check error range of every legal input for `mfu_atan2_w4`."""

    print("Checking function `mfu_atan2_w4`...")

    worst_error = 0.0
    worst_input_y = 0
    worst_input_x = 0
    count = 16**2
    for y in range(-8, 8):
        for x in range(-8, 8):
            ideal_ulp = math.atan2(y / 8, x / 8) / math.pi * 8
            if ideal_ulp < 0: ideal_ulp += 16
            error = abs(mfu_atan2_w4(y, x) - ideal_ulp)
            if error > 8: error -= 16;
            error = abs(error)
            if error > worst_error:
                worst_error = error
                worst_input_y = y
                worst_input_x = x

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at (y, x) = ({worst_input_y}, {worst_input_x})")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_atan2_w8() -> None:
    """Check error range of every legal input for `mfu_atan2_w8`."""

    print("Checking function `mfu_atan2_w8`...")

    worst_error = 0.0
    worst_input_y = 0
    worst_input_x = 0
    count = 256**2
    for y in range(-128, 128):
        for x in range(-128, 128):
            ideal_ulp = math.atan2(y / 128, x / 128) / math.pi * 128
            if ideal_ulp < 0: ideal_ulp += 256
            error = abs(mfu_atan2_w8(y, x) - ideal_ulp)
            if error > 128: error -= 256;
            error = abs(error)
            if error > worst_error:
                worst_error = error
                worst_input_y = y
                worst_input_x = x

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at (y, x) = ({worst_input_y}, {worst_input_x})")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_atan2_w12() -> None:
    """Check error range of every legal input for `mfu_atan2_w12`."""

    print("Checking function `mfu_atan2_w12`...")

    worst_error = 0.0
    worst_input_y = 0
    worst_input_x = 0
    count = 4096**2
    for y in range(-2048, 2048):
        for x in range(-2048, 2048):
            ideal_ulp = math.atan2(y / 2048, x / 2048) / math.pi * 2048
            if ideal_ulp < 0: ideal_ulp += 4096
            error = abs(mfu_atan2_w12(y, x) - ideal_ulp)
            if error > 2048: error -= 4096;
            error = abs(error)
            if error > worst_error:
                worst_error = error
                worst_input_y = y
                worst_input_x = x

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at (y, x) = ({worst_input_y}, {worst_input_x})")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_atan2_w16() -> None:
    """Check error range of every legal input for `mfu_atan2_w16`."""

    print("Checking function `mfu_atan2_w16`...")

    N_RAND = 1000000
    worst_error = 0.0
    worst_input_y = 0
    worst_input_x = 0
    count = 0

    values = list(range(-32768, -32640)) + list(range(-64, 64)) + list(range(32640, 32768))
    values.append(-17905)
    values.append(-1376)
    values.append(1376)
    values.append(17905)
    for y in values:
        for x in values:
            count += 1
            ideal_ulp = math.atan2(y / 32768, x / 32768) / math.pi * 32768
            if ideal_ulp < 0: ideal_ulp += 65536
            error = abs(mfu_atan2_w16(y, x) - ideal_ulp)
            if error > 32768: error -= 65536;
            error = abs(error)
            if error > worst_error:
                worst_error = error
                worst_input_y = y
                worst_input_x = x

    random.seed(16)
    for _ in range(N_RAND):
        count += 1
        y = random.randint(-32768, 32767)
        x = random.randint(-32768, 32767)
        ideal_ulp = math.atan2(y / 32768, x / 32768) / math.pi * 32768
        if ideal_ulp < 0: ideal_ulp += 65536
        error = abs(mfu_atan2_w16(y, x) - ideal_ulp)
        if error > 32768: error -= 65536;
        error = abs(error)
        if error > worst_error:
            worst_error = error
            worst_input_y = y
            worst_input_x = x

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at (y, x) = ({worst_input_y}, {worst_input_x})")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


if __name__ == "__main__":
    check_mfu_atan2_w4()
    check_mfu_atan2_w8()
    check_mfu_atan2_w12()
    check_mfu_atan2_w16()
