"""
Error range test for mfu_invsqrt module.
"""

import math

from mfu_invsqrt import *

MAX_ERROR_ULP = 1.0


def check_mfu_invsqrt_w4() -> None:
    """Check error range of every legal input for `mfu_invsqrt_w4`."""

    print("Checking function `mfu_invsqrt_w4`...")

    worst_error = 0.0
    worst_input = 0
    count = 12
    for a in range(4, 4 + count):
        ideal_ulp = 1 / math.sqrt(a / 16) * 16
        error = abs(mfu_invsqrt_w4(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_invsqrt_w8() -> None:
    """Check error range of every legal input for `mfu_invsqrt_w8`."""

    print("Checking function `mfu_invsqrt_w8`...")

    worst_error = 0.0
    worst_input = 0
    count = 192
    for a in range(64, 64 + count):
        ideal_ulp = 1 / math.sqrt(a / 256) * 256
        error = abs(mfu_invsqrt_w8(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_invsqrt_w12() -> None:
    """Check error range of every legal input for `mfu_invsqrt_w12`."""

    print("Checking function `mfu_invsqrt_w12`...")

    worst_error = 0.0
    worst_input = 0
    count = 3072
    for a in range(1024, 1024 + count):
        ideal_ulp = 1 / math.sqrt(a / 4096) * 4096
        error = abs(mfu_invsqrt_w12(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_invsqrt_w16() -> None:
    """Check error range of every legal input for `mfu_invsqrt_w16`."""

    print("Checking function `mfu_invsqrt_w16`...")

    worst_error = 0.0
    worst_input = 0
    count = 49152
    for a in range(16384, 16384 + count):
        ideal_ulp = 1 / math.sqrt(a / 65536) * 65536
        error = abs(mfu_invsqrt_w16(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_invsqrt_w20() -> None:
    """Check error range of every legal input for `mfu_invsqrt_w20`."""

    print("Checking function `mfu_invsqrt_w20`...")

    worst_error = 0.0
    worst_input = 0
    count = 786432
    for a in range(262144, 262144 + count):
        ideal_ulp = 1 / math.sqrt(a / 1048576) * 1048576
        error = abs(mfu_invsqrt_w20(a) - ideal_ulp)
        if error > worst_error:
            worst_error = error
            worst_input = a

    print(f"Checked {count} legal inputs")
    print(f"Maximum absolute error: {worst_error:.8f} ulp at a = {worst_input}")
    if worst_error <= MAX_ERROR_ULP:
        print("PASS: error range is within 1-ulp\n")
    else:
        print("FAIL: error range exceeds 1-ulp\n")


def check_mfu_invsqrt_w24() -> None:
    """Check error range of every legal input for `mfu_invsqrt_w24`."""

    print("Checking function `mfu_invsqrt_w24`...")

    worst_error = 0.0
    worst_input = 0
    count = 12582912
    for a in range(4194304, 4194304 + count):
        ideal_ulp = 1 / math.sqrt(a / 16777216) * 16777216
        error = abs(mfu_invsqrt_w24(a) - ideal_ulp)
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
    check_mfu_invsqrt_w4()
    check_mfu_invsqrt_w8()
    check_mfu_invsqrt_w12()
    check_mfu_invsqrt_w16()
    check_mfu_invsqrt_w20()
    check_mfu_invsqrt_w24()
