import 'package:flutter/foundation.dart';

/// Everything a day builder needs to draw one day of the calendar.
@immutable
class FabrikCalendarDay {
  /// Creates the state of one day.
  const FabrikCalendarDay({
    required this.date,
    required this.isOutside,
    required this.isToday,
    required this.isDisabled,
    required this.isSelected,
    required this.isRangeStart,
    required this.isRangeEnd,
    required this.isInRange,
  });

  /// The day, at local midnight.
  final DateTime date;

  /// Whether the day belongs to the month before or after the one shown.
  final bool isOutside;

  /// Whether the day is today.
  final bool isToday;

  /// Whether the day is outside the allowed dates or rejected by
  /// `isDayEnabled`. Disabled days cannot be selected.
  final bool isDisabled;

  /// Whether the day is selected. In range mode, every day of the range is
  /// selected, ends included.
  final bool isSelected;

  /// Whether the day starts the selected range.
  final bool isRangeStart;

  /// Whether the day ends the selected range. A one-day range both starts
  /// and ends on the same day.
  final bool isRangeEnd;

  /// Whether the day is part of the selected range, ends included. Use it to
  /// draw the band between [isRangeStart] and [isRangeEnd].
  final bool isInRange;

  @override
  bool operator ==(Object other) =>
      other is FabrikCalendarDay &&
      other.date == date &&
      other.isOutside == isOutside &&
      other.isToday == isToday &&
      other.isDisabled == isDisabled &&
      other.isSelected == isSelected &&
      other.isRangeStart == isRangeStart &&
      other.isRangeEnd == isRangeEnd &&
      other.isInRange == isInRange;

  @override
  int get hashCode => Object.hash(
    date,
    isOutside,
    isToday,
    isDisabled,
    isSelected,
    isRangeStart,
    isRangeEnd,
    isInRange,
  );

  @override
  String toString() => 'FabrikCalendarDay($date)';
}
