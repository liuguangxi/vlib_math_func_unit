"""
Fixed-point reference model for the mfu_asin series RTL.
"""

import math
from functools import cache

"""Constants for w20 and w24"""
_COEFF_FRAC_BITS = 2
_COEFF_SCALE = 1 << _COEFF_FRAC_BITS
_W16_K1 = 12
_W16_K2 = 3
_W20_K1 = 15
_W20_K2 = 4


def _round_positive(value: float) -> int:
    """Round a non-negative value to the nearest integer, with ties upward."""

    return math.floor(value + 0.5)


def mfu_asin_w4(a: int) -> int:
    """Return the inverse sine approximation for parameter w = 4.
    Input:
        a: 4 bits unsigned integer, value range [0, 15], fixed-point format ufix(4,4)
    Return:
        4 bits unsigned integer, fixed-point format ufix(4,5)
    """

    if not 0 <= a <= 15:
        raise ValueError("a must be in the range [0, 15]")

    a_flt = a / 16
    z_flt = math.asin(a_flt) / math.pi
    z = round(z_flt * 32)
    return z


def mfu_asin_w8(a: int) -> int:
    """Return the inverse sine approximation for parameter w = 8.
    Input:
        a: 8 bits unsigned integer, value range [0, 255], fixed-point format ufix(8,8)
    Return:
        8 bits unsigned integer, fixed-point format ufix(8,9)
    """

    if not 0 <= a <= 255:
        raise ValueError("a must be in the range [0, 255]")

    a_flt = a / 256
    z_flt = math.asin(a_flt) / math.pi
    z = round(z_flt * 512)
    return z


def mfu_asin_w12(a: int) -> int:
    """Return the inverse sine approximation for parameter w = 12.
    Input:
        a: 12 bits unsigned integer, value range [0, 4095], fixed-point format ufix(12,12)
    Return:
        12 bits unsigned integer, fixed-point format ufix(12,13)
    """

    if not 0 <= a <= 4095:
        raise ValueError("a must be in the range [0, 4095]")

    a_flt = a / 4096
    z_flt = math.asin(a_flt) / math.pi
    z = round(z_flt * 8192)
    return z


@cache
def _w16_coefficients(segment: int) -> tuple[int, int, int, int]:
    """Return a w16 segment start, width, and Q2 endpoint coefficients."""

    subsegments = 1 << _W16_K2
    group = segment // subsegments + 1
    subsegment = segment % subsegments
    group_start = (1 << 16) - (1 << (16 - group + 1))
    segment_width = 1 << (13 - group if group <= _W16_K1 else 1)
    start = group_start + subsegment * segment_width
    scale = 1 << 17
    x0 = start / 65536.0
    x1 = (start + segment_width) / 65536.0
    y0 = math.asin(x0) / math.pi * scale
    y1 = math.asin(x1) / math.pi * scale
    ym = math.asin((x0 + x1) / 2.0) / math.pi * scale

    base = _round_positive(y0 * _COEFF_SCALE)
    delta = _round_positive((y1 - y0) * _COEFF_SCALE)
    sag = _round_positive((ym - (y0 + y1) / 2.0) * _COEFF_SCALE)
    return start, segment_width, base, delta, sag


def mfu_asin_w16(a: int) -> int:
    """Return the inverse sine approximation for parameter w = 16.
    Input:
        a: 16 bits unsigned integer, value range [0, 65535], fixed-point format ufix(16,16)
    Return:
        16 bits unsigned integer, fixed-point format ufix(16,17)
    """

    if not 0 <= a <= 65535:
        raise ValueError("a must be in the range [0, 65535]")

    distance = 65536 - a
    if distance <= 16:
        group = 13
        group_start = 65520
    else:
        group = 1
        while distance <= (1 << (16 - group)):
            group += 1
        group_start = 65536 - (1 << (17 - group))

    segment_width = 1 << (13 - group if group <= 12 else 1)
    subsegment = (a - group_start) // segment_width
    segment = (group - 1) * (1 << _W16_K2) + subsegment
    start, segment_width, base, delta, sag = _w16_coefficients(segment)
    remainder = a - start

    denominator = 4 * segment_width * segment_width
    numerator = (
        base * segment_width * segment_width
        + delta * remainder * segment_width
        + 4 * sag * remainder * (segment_width - remainder)
    )
    z = (numerator + denominator // 2) // denominator
    return z


def _solve_w20_remez(matrix: list[list[float]], values: list[float]) -> list[float]:
    """Solve a four-equation system for one quadratic Remez iteration."""

    rows = [matrix[idx][:] + [values[idx]] for idx in range(4)]
    for col in range(4):
        pivot = max(range(col, 4), key=lambda row: abs(rows[row][col]))
        rows[col], rows[pivot] = rows[pivot], rows[col]
        scale = rows[col][col]
        rows[col] = [value / scale for value in rows[col]]
        for row in range(4):
            if row != col:
                factor = rows[row][col]
                rows[row] = [
                    rows[row][idx] - factor * rows[col][idx]
                    for idx in range(5)
                ]
    return [rows[idx][4] for idx in range(4)]


def _w20_minimax_fit(segment: int) -> tuple[int, int, float, float, float]:
    """Return segment start, width, and minimax A/B/C for p(t)=A+B*t+C*t^2."""

    subsegments = 1 << _W20_K2
    group = segment // subsegments + 1
    subsegment = segment % subsegments
    if group <= _W20_K1:
        group_start = (1 << 20) - (1 << (20 - group + 1))
        segment_width = 1 << (20 - group - _W20_K2)
    else:
        group_start = (1 << 20) - (1 << (20 - _W20_K1))
        segment_width = 1 << (20 - _W20_K1 - _W20_K2)
    start = group_start + subsegment * segment_width
    t_max = (segment_width - 1) / segment_width
    x_start = start / (1 << 20)
    x_step = segment_width / (1 << 20)
    y_scale = 1 << 21

    def target(t_value: float) -> float:
        return math.asin(x_start + x_step * t_value) / math.pi * y_scale

    extrema = [0.0, t_max / 3.0, (2.0 * t_max) / 3.0, t_max]
    coefficients = [0.0, 0.0, 0.0, 0.0]
    for _ in range(12):
        matrix = [
            [1.0, t_value, t_value * t_value, 1.0 if idx % 2 == 0 else -1.0]
            for idx, t_value in enumerate(extrema)
        ]
        coefficients = _solve_w20_remez(matrix, [target(t_value) for t_value in extrema])
        fit_coefficients = tuple(coefficients)

        def error(
            t_value: float,
            fit_coefficients: tuple[float, ...] = fit_coefficients,
        ) -> float:
            return (
                fit_coefficients[0]
                + fit_coefficients[1] * t_value
                + fit_coefficients[2] * t_value * t_value
                - target(t_value)
            )

        candidates: list[tuple[float, float]] = []
        sample_count = 256
        for idx in range(sample_count + 1):
            t_value = t_max * idx / sample_count
            current_error = error(t_value)
            if idx == 0 or idx == sample_count or (
                abs(current_error) >= abs(error(t_max * (idx - 1) / sample_count))
                and abs(current_error) >= abs(error(t_max * (idx + 1) / sample_count))
            ):
                candidates.append((t_value, current_error))

        alternating: list[tuple[float, float]] = []
        for candidate in candidates:
            if alternating and (alternating[-1][1] >= 0.0) == (candidate[1] >= 0.0):
                if abs(candidate[1]) > abs(alternating[-1][1]):
                    alternating[-1] = candidate
            else:
                alternating.append(candidate)

        if len(alternating) > 4:
            windows = [alternating[idx : idx + 4] for idx in range(len(alternating) - 3)]
            alternating = max(
                windows,
                key=lambda window: min(abs(item[1]) for item in window),
            )
        if len(alternating) != 4:
            break

        next_extrema = [item[0] for item in alternating]
        if max(abs(next_extrema[idx] - extrema[idx]) for idx in range(4)) < 1e-12:
            extrema = next_extrema
            break
        extrema = next_extrema

    return start, segment_width, coefficients[0], coefficients[1], coefficients[2]


@cache
def _w20_minimax_coefficients(segment: int) -> tuple[int, int, int, int, int]:
    """Return start, width, and Q2 rounded minimax polynomial coefficients."""

    start, segment_width, coeff_a, coeff_b, coeff_c = _w20_minimax_fit(segment)
    return (
        start,
        segment_width,
        _round_positive(coeff_a * 4.0),
        _round_positive(coeff_b * 4.0),
        _round_positive(coeff_c * 4.0),
    )


def mfu_asin_w20(a: int) -> int:
    """Return the inverse sine approximation for parameter w = 20.
    Input:
        a: 20 bits unsigned integer, value range [0, 1048575], fixed-point format ufix(20,20)
    Return:
        20 bits unsigned integer, fixed-point format ufix(20,21)
    """

    if not 0 <= a <= 1048575:
        raise ValueError("a must be in the range [0, 1048575]")

    distance = 1048576 - a
    if distance <= 32:
        group = 16
        group_start = 1048544
        segment_width = 2
    else:
        group = 1
        while distance <= (1 << (20 - group)):
            group += 1
        group_start = 1048576 - (1 << (21 - group))
        segment_width = 1 << (16 - group)
    subsegment = (a - group_start) // segment_width
    segment = (group - 1) * 16 + subsegment
    start, segment_width, coeff_a, coeff_b, coeff_c = _w20_minimax_coefficients(segment)
    remainder = a - start
    denominator = 4 * segment_width * segment_width
    numerator = (
        coeff_a * segment_width * segment_width
        + coeff_b * remainder * segment_width
        + coeff_c * remainder * remainder
    )
    z = (numerator + denominator // 2) // denominator
    return z
