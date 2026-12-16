"""Scan fixed-point vectoring CORDIC parameters for atan2.

Examples (run from the model directory):
    uv run python scan_mfu_atan2.py --width 12 --shift 11 --iterations 12 --frac-bits 15
    uv run python scan_mfu_atan2.py --width 8 --explore --shifts 4:12 \
        --iteration-counts 4:16 --frac-bit-counts 8:16 --stride 1

Ranges use inclusive start and exclusive end, for example ``4:12`` scans 4 through 11.
The exploration mode ranks passing configurations by the sum of shift, iteration count,
and angle fractional bits; use ``--stride 1`` to check every legal input pair.
"""

import argparse
import math
from collections.abc import Iterable
from dataclasses import dataclass
from itertools import product


@dataclass(frozen=True)
class ScanResult:
    width: int
    shift: int
    iterations: int
    frac_bits: int
    max_error_ulp: float
    worst_y: int
    worst_x: int
    passed: bool


def parse_values(value: str) -> list[int]:
    """Parse a comma-separated integer list or an inclusive-start range."""
    if ":" in value:
        start_text, end_text = value.split(":", maxsplit=1)
        start = int(start_text)
        end = int(end_text)
        if end <= start:
            raise argparse.ArgumentTypeError("range end must be greater than range start")
        return list(range(start, end))
    try:
        return [int(item) for item in value.split(",")]
    except ValueError as error:
        raise argparse.ArgumentTypeError("expected integers, a comma list, or start:end") from error


def cordic_atan2(
    y: int,
    x: int,
    width: int,
    shift: int,
    iterations: int,
    frac_bits: int,
    angle_steps: tuple[int, ...] | None = None,
) -> int:
    """Evaluate one input pair with the requested integer CORDIC parameters."""
    minimum = -(1 << (width - 1))
    maximum = (1 << (width - 1)) - 1
    if not minimum <= y <= maximum or not minimum <= x <= maximum:
        raise ValueError(f"inputs must be in the range [{minimum}, {maximum}]")
    if iterations < 1 or shift < 0 or frac_bits <= width - 1:
        raise ValueError("iterations must be positive, shift nonnegative, and frac_bits > width - 1")
    if angle_steps is None:
        angle_steps = tuple(
            round(math.atan(2.0 ** -index) / math.pi * (1 << frac_bits))
            for index in range(iterations)
        )

    x_value = x << shift
    y_value = y << shift
    angle = 0
    if x < 0:
        angle = 1 << frac_bits
        x_value = -x_value
        y_value = -y_value

    for index in range(iterations):
        angle_step = angle_steps[index]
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

    output_shift = frac_bits - width + 1
    rounded = (angle + (1 << (output_shift - 1))) >> output_shift
    z = 0 if (x == 0 and y == 0) else rounded & ((1 << width) - 1)
    return z


def measure_error(
    width: int,
    shift: int,
    iterations: int,
    frac_bits: int,
    stride: int = 1,
    limit: float = 1.0,
) -> ScanResult:
    """Measure maximum circular output error over all inputs at the given stride."""
    if width < 2:
        raise ValueError("width must be at least 2")
    if stride < 1:
        raise ValueError("stride must be at least 1")
    if frac_bits <= width - 1:
        raise ValueError("frac_bits must be greater than width - 1 for rounded output")

    minimum = -(1 << (width - 1))
    maximum = (1 << (width - 1)) - 1
    output_scale = 1 << (width - 1)
    angle_steps = tuple(
        round(math.atan(2.0 ** -index) / math.pi * (1 << frac_bits))
        for index in range(iterations)
    )
    worst_error = -1.0
    worst_y = minimum
    worst_x = minimum

    for y in range(minimum, maximum + 1, stride):
        for x in range(minimum, maximum + 1, stride):
            result = cordic_atan2(y, x, width, shift, iterations, frac_bits, angle_steps)
            ideal = math.atan2(y, x) / math.pi * output_scale
            if ideal < 0.0:
                ideal += 1 << width
            error = abs(result - ideal)
            error = min(error, (1 << width) - error)
            if error > worst_error:
                worst_error = error
                worst_y = y
                worst_x = x

    return ScanResult(
        width=width,
        shift=shift,
        iterations=iterations,
        frac_bits=frac_bits,
        max_error_ulp=worst_error,
        worst_y=worst_y,
        worst_x=worst_x,
        passed=(worst_error < limit),
    )


def explore_parameters(
    width: int,
    shifts: Iterable[int],
    iteration_counts: Iterable[int],
    frac_bit_counts: Iterable[int],
    stride: int,
    limit: float,
) -> list[ScanResult]:
    """Return passing configurations ranked by the sum of their parameters."""
    results = []
    for shift, iterations, frac_bits in product(shifts, iteration_counts, frac_bit_counts):
        if shift < 0 or iterations < 1 or frac_bits <= width - 1:
            continue
        result = measure_error(width, shift, iterations, frac_bits, stride, limit)
        print(
            f"shift={shift:2d} iterations={iterations:2d} frac_bits={frac_bits:2d} "
            f"max_error={result.max_error_ulp:.8f} ulp "
            f"at (y, x)=({result.worst_y}, {result.worst_x}) "
            f"{'PASS' if result.passed else 'FAIL'}",
            flush=True,
        )
        if result.passed:
            results.append(result)

    return sorted(
        results,
        key=lambda result: (
            result.shift + result.iterations + result.frac_bits,
            result.shift,
            result.iterations,
            result.frac_bits,
        ),
    )


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--width", type=int, required=True, help="signed input and output width")
    parser.add_argument("--shift", type=int, help="input coordinate left shift for one-point analysis")
    parser.add_argument("--iterations", type=int, help="CORDIC iteration count for one-point analysis")
    parser.add_argument("--frac-bits", type=int, help="angle fractional bits for one-point analysis")
    parser.add_argument("--explore", action="store_true", help="scan parameter combinations")
    parser.add_argument("--shifts", default="0:17", help="exploration shifts: list or start:end")
    parser.add_argument("--iteration-counts", default="1:25", help="iteration counts: list or start:end")
    parser.add_argument("--frac-bit-counts", default="8:25", help="angle frac bits: list or start:end")
    parser.add_argument("--stride", type=int, default=1, help="input sampling stride; 1 is exhaustive")
    parser.add_argument("--limit", type=float, default=1.0, help="strict maximum error limit in ulp")
    args = parser.parse_args()

    if args.explore:
        passing = explore_parameters(
            args.width,
            parse_values(args.shifts),
            parse_values(args.iteration_counts),
            parse_values(args.frac_bit_counts),
            args.stride,
            args.limit,
        )
        if passing:
            best = passing[0]
            print(
                "Best by shift + iterations + frac_bits: "
                f"shift={best.shift}, iterations={best.iterations}, frac_bits={best.frac_bits}, "
                f"max_error={best.max_error_ulp:.8f} ulp"
            )
        else:
            print("No passing configurations found.")
        return

    if None in (args.shift, args.iterations, args.frac_bits):
        parser.error("single-configuration analysis requires --shift, --iterations, and --frac-bits")
    result = measure_error(
        args.width,
        args.shift,
        args.iterations,
        args.frac_bits,
        args.stride,
        args.limit,
    )
    print(
        f"width={result.width} shift={result.shift} iterations={result.iterations} "
        f"frac_bits={result.frac_bits} max_error={result.max_error_ulp:.8f} ulp "
        f"at (y, x)=({result.worst_y}, {result.worst_x}) "
        f"{'PASS' if result.passed else 'FAIL'}"
    )


if __name__ == "__main__":
    main()
