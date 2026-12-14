"""
Fixed-point reference model for the mfu_atanh series RTL.
"""

import math
from functools import cache

"""Constants for w16"""
_W16_K1 = 12
_W16_K2 = 3
_W16_OUT_FRAC_BITS = 13
_W16_COEFF_FRAC_BITS = 2

"""Constants for w20"""
_W20_K1 = 15
_W20_K2 = 4
_W20_OUT_FRAC_BITS = 17
_W20_COEFF_FRAC_BITS = 2


def mfu_atanh_w4(a: int) -> int:
    """Return the inverse hyperbolic tangent approximation for parameter w = 4.
    Input:
        a: 4 bits unsigned integer, value range [0, 15], fixed-point format ufix(4,4)
    Return:
        4 bits unsigned integer, fixed-point format ufix(4,3)
    """

    if not 0 <= a <= 15:
        raise ValueError("a must be in the range [0, 15]")

    a_flt = a / 16
    z_flt = math.atanh(a_flt)
    z = round(z_flt * 8)
    return z


def mfu_atanh_w8(a: int) -> int:
    """Return the inverse hyperbolic tangent approximation for parameter w = 8.
    Input:
        a: 8 bits unsigned integer, value range [0, 255], fixed-point format ufix(8,8)
    Return:
        8 bits unsigned integer, fixed-point format ufix(8,6)
    """

    if not 0 <= a <= 255:
        raise ValueError("a must be in the range [0, 255]")

    a_flt = a / 256
    z_flt = math.atanh(a_flt)
    z = round(z_flt * 64)
    return z


def mfu_atanh_w12(a: int) -> int:
    """Return the inverse hyperbolic tangent approximation for parameter w = 12.
    Input:
        a: 12 bits unsigned integer, value range [0, 4095], fixed-point format ufix(12,12)
    Return:
        12 bits unsigned integer, fixed-point format ufix(12,9)
    """

    if not 0 <= a <= 4095:
        raise ValueError("a must be in the range [0, 4095]")

    a_flt = a / 4096
    z_flt = math.atanh(a_flt)
    z = round(z_flt * 512)
    return z


def _solve_linear(matrix: list[list[float]], values: list[float]) -> list[float]:
    """Solve a small dense system with pivoted Gaussian elimination."""
    rows = [matrix[idx][:] + [values[idx]] for idx in range(len(values))]
    for col in range(len(values)):
        pivot = max(range(col, len(values)), key=lambda row: abs(rows[row][col]))
        rows[col], rows[pivot] = rows[pivot], rows[col]
        scale = rows[col][col]
        rows[col] = [value / scale for value in rows[col]]
        for row in range(len(values)):
            if row != col:
                factor = rows[row][col]
                rows[row] = [rows[row][idx] - factor * rows[col][idx]
                             for idx in range(len(values) + 1)]
    return [rows[idx][-1] for idx in range(len(values))]


def _segment_info(width: int, k1: int, k2: int, segment: int) -> tuple[int, int]:
    """Return integer start and width for one nonuniform segment."""
    subsegments = 1 << k2
    group = segment // subsegments + 1
    subsegment = segment % subsegments
    if group <= k1:
        start = (1 << width) - (1 << (width - group + 1))
        segment_width = 1 << (width - group - k2)
    else:
        start = (1 << width) - (1 << (width - k1))
        segment_width = 1 << (width - k1 - k2)
    return start + subsegment * segment_width, segment_width


def _minimax_fit(width: int, out_frac: int, k1: int, k2: int,
                 segment: int) -> tuple[float, float, float]:
    """Fit A+B*t+C*t^2 on the integer points in one segment."""
    start, segment_width = _segment_info(width, k1, k2, segment)
    t_max = (segment_width - 1) / segment_width
    x_start = start / (1 << width)
    x_step = segment_width / (1 << width)
    y_scale = 1 << out_frac

    if segment_width == 2:
        y_start = math.atanh(x_start) * y_scale
        y_end = math.atanh(x_start + x_step / 2.0) * y_scale
        return y_start, 2.0 * (y_end - y_start), 0.0

    def target(t_value: float) -> float:
        return math.atanh(x_start + x_step * t_value) * y_scale

    extrema = [0.0, t_max / 3.0, (2.0 * t_max) / 3.0, t_max]
    coefficients = [0.0, 0.0, 0.0]
    for _ in range(20):
        matrix = []
        for idx, t_value in enumerate(extrema):
            matrix.append([1.0, t_value, t_value * t_value,
                           1.0 if idx % 2 == 0 else -1.0])
        solution = _solve_linear(matrix, [target(t) for t in extrema])
        coefficients = solution[:3]
        fit_coefficients = tuple(coefficients)

        def error(t_value: float,
                 fit_coefficients: tuple[float, ...] = fit_coefficients) -> float:
            return (fit_coefficients[0] + fit_coefficients[1] * t_value
                    + fit_coefficients[2] * t_value * t_value - target(t_value))

        candidates = []
        sample_count = 256
        values = [t_max * idx / sample_count for idx in range(sample_count + 1)]
        errors = [error(t_value) for t_value in values]
        for idx in range(sample_count + 1):
            if idx == 0 or idx == sample_count or (
                abs(errors[idx]) >= abs(errors[idx - 1])
                and abs(errors[idx]) >= abs(errors[idx + 1])
            ):
                candidates.append((values[idx], errors[idx]))

        alternating = []
        for candidate in candidates:
            if alternating and (alternating[-1][1] >= 0.0) == (candidate[1] >= 0.0):
                if abs(candidate[1]) > abs(alternating[-1][1]):
                    alternating[-1] = candidate
            else:
                alternating.append(candidate)
        if len(alternating) > 4:
            windows = [alternating[idx:idx + 4]
                       for idx in range(len(alternating) - 3)]
            alternating = max(windows, key=lambda window: min(abs(item[1]) for item in window))
        if len(alternating) != 4:
            break

        next_extrema = [item[0] for item in alternating]
        if max(abs(next_extrema[idx] - extrema[idx]) for idx in range(4)) < 1e-12:
            break
        extrema = next_extrema
    return coefficients[0], coefficients[1], coefficients[2]


@cache
def _w16_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 minimax coefficients for one w16 segment."""
    coeff_scale = 1 << _W16_COEFF_FRAC_BITS
    values = _minimax_fit(16, _W16_OUT_FRAC_BITS, _W16_K1, _W16_K2, segment)
    return tuple(math.floor(value * coeff_scale + 0.5) for value in values)


def mfu_atanh_w16(a: int) -> int:
    """Return the inverse hyperbolic tangent approximation for parameter w = 16.
    Input:
        a: 16 bits unsigned integer, value range [0, 65535], fixed-point format ufix(16,16)
    Return:
        16 bits unsigned integer, fixed-point format ufix(16,13)
    """

    if not 0 <= a <= 65535:
        raise ValueError("a must be in the range [0, 65535]")

    distance = 65536 - a
    if distance <= 16:
        group = _W16_K1 + 1
        group_start = 65520
    else:
        group = 1
        while distance <= (1 << (16 - group)):
            group += 1
        group_start = 65536 - (1 << (17 - group))

    if group <= _W16_K1:
        segment_width = 1 << (13 - group)
    else:
        segment_width = 2
    subsegment = (a - group_start) // segment_width
    segment = ((group - 1) * (1 << _W16_K2)) + subsegment
    remainder = a - group_start - (subsegment * segment_width)
    coeff_a, coeff_b, coeff_c = _w16_coefficients(segment)

    denominator = (1 << _W16_COEFF_FRAC_BITS) * segment_width * segment_width
    numerator = (coeff_a * segment_width * segment_width
                 + coeff_b * remainder * segment_width
                 + coeff_c * remainder * remainder)
    z = (numerator + denominator // 2) // denominator
    return z


@cache
def _w20_coefficients(segment: int) -> tuple[int, int, int]:
    """Return Q2 minimax coefficients for one w20 segment."""
    coeff_scale = 1 << _W20_COEFF_FRAC_BITS
    values = _minimax_fit(20, _W20_OUT_FRAC_BITS, _W20_K1, _W20_K2, segment)
    return tuple(math.floor(value * coeff_scale + 0.5) for value in values)


def mfu_atanh_w20(a: int) -> int:
    """Return the inverse hyperbolic tangent approximation for parameter w = 20.
    Input:
        a: 20 bits unsigned integer, value range [0, 1048575], fixed-point format ufix(20,20)
    Return:
        20 bits unsigned integer, fixed-point format ufix(20,17)
    """

    if not 0 <= a <= 1048575:
        raise ValueError("a must be in the range [0, 1048575]")

    distance = 1048576 - a
    if distance <= 32:
        group = _W20_K1 + 1
        group_start = 1048544
    else:
        group = 1
        while distance <= (1 << (20 - group)):
            group += 1
        group_start = 1048576 - (1 << (21 - group))

    if group <= _W20_K1:
        segment_width = 1 << (16 - group)
    else:
        segment_width = 2
    subsegment = (a - group_start) // segment_width
    segment = ((group - 1) * (1 << _W20_K2)) + subsegment
    remainder = a - group_start - (subsegment * segment_width)
    coeff_a, coeff_b, coeff_c = _w20_coefficients(segment)

    denominator = (1 << _W20_COEFF_FRAC_BITS) * segment_width * segment_width
    numerator = (coeff_a * segment_width * segment_width
                 + coeff_b * remainder * segment_width
                 + coeff_c * remainder * remainder)
    z = (numerator + denominator // 2) // denominator
    return z
