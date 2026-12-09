"""
Error range test for mfu_cos module.
"""

import math

from mfu_cos import *

MAX_ERROR_ULP = 1.0


def check_mfu_cos_w4() -> None:
    """Check error range of every legal input for `mfu_cos_w4`."""

    print("Checking function `mfu_cos_w4`...")

    worst_error = 0.0
    worst_input = 0
    count = 16
    for a in range(count):
        ideal_ulp = math.cos(math.pi * a / 8) * 8
        error = abs(mfu_cos_w4(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_cos_w8() -> None:
    """Check error range of every legal input for `mfu_cos_w8`."""

    print("Checking function `mfu_cos_w8`...")

    worst_error = 0.0
    worst_input = 0
    count = 256
    for a in range(count):
        ideal_ulp = math.cos(math.pi * a / 128) * 128
        error = abs(mfu_cos_w8(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_cos_w12() -> None:
    """Check error range of every legal input for `mfu_cos_w12`."""

    print("Checking function `mfu_cos_w12`...")

    worst_error = 0.0
    worst_input = 0
    count = 4096
    for a in range(count):
        ideal_ulp = math.cos(math.pi * a / 2048) * 2048
        error = abs(mfu_cos_w12(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_cos_w16() -> None:
    """Check error range of every legal input for `mfu_cos_w16`."""

    print("Checking function `mfu_cos_w16`...")

    worst_error = 0.0
    worst_input = 0
    count = 65536
    for a in range(count):
        ideal_ulp = math.cos(math.pi * a / 32768) * 32768
        error = abs(mfu_cos_w16(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_cos_w20() -> None:
    """Check error range of every legal input for `mfu_cos_w20`."""

    print("Checking function `mfu_cos_w20`...")

    worst_error = 0.0
    worst_input = 0
    count = 1048576
    for a in range(count):
        ideal_ulp = math.cos(math.pi * a / 524288) * 524288
        error = abs(mfu_cos_w20(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_cos_w24() -> None:
    """Check error range of every legal input for `mfu_cos_w24`."""

    print("Checking function `mfu_cos_w24`...")

    worst_error = 0.0
    worst_input = 0
    count = 16777216
    for a in range(count):
        ideal_ulp = math.cos(math.pi * a / 8388608) * 8388608
        error = abs(mfu_cos_w24(a) - ideal_ulp)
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
    check_mfu_cos_w4()
    check_mfu_cos_w8()
    check_mfu_cos_w12()
    check_mfu_cos_w16()
    check_mfu_cos_w20()
    check_mfu_cos_w24()
