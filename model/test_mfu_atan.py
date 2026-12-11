"""
Error range test for mfu_atan module.
"""

import math

from mfu_atan import *

MAX_ERROR_ULP = 1.0


def check_mfu_atan_w4() -> None:
    """Check error range of every legal input for `mfu_atan_w4`."""

    print("Checking function `mfu_atan_w4`...")

    worst_error = 0.0
    worst_input = 0
    count = 16
    for a in range(count):
        ideal_ulp = math.atan(a / 16) / math.pi * 64
        error = abs(mfu_atan_w4(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_atan_w8() -> None:
    """Check error range of every legal input for `mfu_atan_w8`."""

    print("Checking function `mfu_atan_w8`...")

    worst_error = 0.0
    worst_input = 0
    count = 256
    for a in range(count):
        ideal_ulp = math.atan(a / 256) / math.pi * 1024
        error = abs(mfu_atan_w8(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_atan_w12() -> None:
    """Check error range of every legal input for `mfu_atan_w12`."""

    print("Checking function `mfu_atan_w12`...")

    worst_error = 0.0
    worst_input = 0
    count = 4096
    for a in range(count):
        ideal_ulp = math.atan(a / 4096) / math.pi * 16384
        error = abs(mfu_atan_w12(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_atan_w16() -> None:
    """Check error range of every legal input for `mfu_atan_w16`."""

    print("Checking function `mfu_atan_w16`...")

    worst_error = 0.0
    worst_input = 0
    count = 65536
    for a in range(count):
        ideal_ulp = math.atan(a / 65536) / math.pi * 262144
        error = abs(mfu_atan_w16(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_atan_w20() -> None:
    """Check error range of every legal input for `mfu_atan_w20`."""

    print("Checking function `mfu_atan_w20`...")

    worst_error = 0.0
    worst_input = 0
    count = 1048576
    for a in range(count):
        ideal_ulp = math.atan(a / 1048576) / math.pi * 4194304
        error = abs(mfu_atan_w20(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_atan_w24() -> None:
    """Check error range of every legal input for `mfu_atan_w24`."""

    print("Checking function `mfu_atan_w24`...")

    worst_error = 0.0
    worst_input = 0
    count = 16777216
    for a in range(count):
        ideal_ulp = math.atan(a / 16777216) / math.pi * 67108864
        error = abs(mfu_atan_w24(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


if __name__ == "__main__":
    check_mfu_atan_w4()
    check_mfu_atan_w8()
    check_mfu_atan_w12()
    check_mfu_atan_w16()
    check_mfu_atan_w20()
    check_mfu_atan_w24()
