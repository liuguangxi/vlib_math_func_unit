"""
Error range test for mfu_atanh module.
"""

import math

from mfu_atanh import *

MAX_ERROR_ULP = 1.0


def check_mfu_atanh_w4() -> None:
    """Check error range of every legal input for `mfu_atanh_w4`."""

    print("Checking function `mfu_atanh_w4`...")

    worst_error = 0.0
    worst_input = 0
    count = 16
    for a in range(count):
        ideal_ulp = math.atanh(a / 16) * 8
        error = abs(mfu_atanh_w4(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_atanh_w8() -> None:
    """Check error range of every legal input for `mfu_atanh_w8`."""

    print("Checking function `mfu_atanh_w8`...")

    worst_error = 0.0
    worst_input = 0
    count = 256
    for a in range(count):
        ideal_ulp = math.atanh(a / 256) * 64
        error = abs(mfu_atanh_w8(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_atanh_w12() -> None:
    """Check error range of every legal input for `mfu_atanh_w12`."""

    print("Checking function `mfu_atanh_w12`...")

    worst_error = 0.0
    worst_input = 0
    count = 4096
    for a in range(count):
        ideal_ulp = math.atanh(a / 4096) * 512
        error = abs(mfu_atanh_w12(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_atanh_w16() -> None:
    """Check error range of every legal input for `mfu_atanh_w16`."""

    print("Checking function `mfu_atanh_w16`...")

    worst_error = 0.0
    worst_input = 0
    count = 65536
    for a in range(count):
        ideal_ulp = math.atanh(a / 65536) * 8192
        error = abs(mfu_atanh_w16(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_atanh_w20() -> None:
    """Check error range of every legal input for `mfu_atanh_w20`."""

    print("Checking function `mfu_atanh_w20`...")

    worst_error = 0.0
    worst_input = 0
    count = 1048576
    for a in range(count):
        ideal_ulp = math.atanh(a / 1048576) * 131072
        error = abs(mfu_atanh_w20(a) - ideal_ulp)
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
    check_mfu_atanh_w4()
    check_mfu_atanh_w8()
    check_mfu_atanh_w12()
    check_mfu_atanh_w16()
    check_mfu_atanh_w20()
