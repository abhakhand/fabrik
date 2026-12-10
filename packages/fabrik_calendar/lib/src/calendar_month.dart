import 'package:flutter/foundation.dart';

import 'dates.dart';

/// A calendar month, such as December 2026.
///
/// ```dart
/// final month = FabrikCalendarMonth(2026, 12);
/// final weeks = month.weeks(firstDayOfWeek: DateTime.monday);
/// // weeks.first starts on Monday 30 November 2026.
/// ```
@immutable
class FabrikCalendarMonth implements Comparable<FabrikCalendarMonth> {
  /// Creates the month. A [month] outside 1–12 rolls over into the next or
  /// previous year, as it does for [DateTime].
  factory FabrikCalendarMonth(int year, int month) {
    final first = DateTime(year, month);
    return FabrikCalendarMonth._(first.year, first.month);
  }

  /// The month that contains [date].
  factory FabrikCalendarMonth.of(DateTime date) =>
      FabrikCalendarMonth._(date.year, date.month);

  const FabrikCalendarMonth._(this.year, this.month);

  /// The year.
  final int year;

  /// The month, from 1 (January) to 12 (December).
  final int month;

  /// The first day of the month, at local midnight.
  DateTime get firstDay => DateTime(year, month);

  /// The last day of the month, at local midnight.
  DateTime get lastDay => DateTime(year, month + 1, 0);

  /// The number of days in the month.
  int get dayCount => lastDay.day;

  /// The month after this one.
  FabrikCalendarMonth get next => FabrikCalendarMonth(year, month + 1);

  /// The month before this one.
  FabrikCalendarMonth get previous => FabrikCalendarMonth(year, month - 1);

  /// Returns the month [count] months after this one (or before, if
  /// negative).
  FabrikCalendarMonth add(int count) =>
      FabrikCalendarMonth(year, month + count);

  /// Whether [date] falls in this month.
  bool contains(DateTime date) => date.year == year && date.month == month;

  /// The days to show for this month, in rows of seven.
  ///
  /// Each row starts on [firstDayOfWeek], a [DateTime] weekday constant such
  /// as [DateTime.monday]. The first and last rows include days from the
  /// months on either side.
  ///
  /// With [sixWeeks], there are always six rows, so a calendar keeps the same
  /// height from month to month. Otherwise there are four to six.
  List<List<DateTime>> weeks({
    required int firstDayOfWeek,
    bool sixWeeks = false,
  }) {
    if (firstDayOfWeek < DateTime.monday || firstDayOfWeek > DateTime.sunday) {
      throw ArgumentError.value(
        firstDayOfWeek,
        'firstDayOfWeek',
        'Use a DateTime weekday constant, such as DateTime.monday',
      );
    }

    final leading = (firstDay.weekday - firstDayOfWeek) % 7;
    final start = addDays(firstDay, -leading);
    final rows = sixWeeks ? 6 : ((leading + dayCount) / 7).ceil();

    return [
      for (var row = 0; row < rows; row++)
        [for (var col = 0; col < 7; col++) addDays(start, row * 7 + col)],
    ];
  }

  @override
  int compareTo(FabrikCalendarMonth other) => year != other.year
      ? year.compareTo(other.year)
      : month.compareTo(other.month);

  /// Whether this month comes before [other].
  bool isBefore(FabrikCalendarMonth other) => compareTo(other) < 0;

  /// Whether this month comes after [other].
  bool isAfter(FabrikCalendarMonth other) => compareTo(other) > 0;

  @override
  bool operator ==(Object other) =>
      other is FabrikCalendarMonth &&
      other.year == year &&
      other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => 'FabrikCalendarMonth($year, $month)';
}
