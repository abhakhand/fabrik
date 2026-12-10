import 'package:flutter/foundation.dart';

import 'calendar_day.dart';
import 'calendar_month.dart';
import 'dates.dart';

/// How a [FabrikCalendarController] treats a tapped day.
enum FabrikCalendarSelectionMode {
  /// One day at a time. Selecting a day replaces the previous one.
  single,

  /// Any number of days. Selecting a day toggles it.
  multiple,

  /// A start and an end day.
  range,
}

/// Holds the month a calendar shows and the days selected in it.
///
/// Keep it outside your widgets, like a `TextEditingController`, and pass it
/// to `FabrikMonthView`. Every method works without a widget, so the
/// selection rules can be unit-tested.
///
/// ```dart
/// final controller = FabrikCalendarController(
///   selectionMode: FabrikCalendarSelectionMode.range,
///   firstDate: DateTime.now(),
///   isDayEnabled: (day) => day.weekday != DateTime.sunday,
/// );
/// ```
///
/// All dates are compared by calendar day: the time of day is ignored, and
/// the dates the controller returns are local midnight.
class FabrikCalendarController extends ChangeNotifier {
  /// Creates a controller.
  ///
  /// [firstDate] and [lastDate] bound the days that can be selected and the
  /// months that can be shown. [isDayEnabled] can disable further days, such
  /// as weekends or booked dates.
  ///
  /// Give the starting selection with [selectedDate] (single mode),
  /// [selectedDates] (multiple mode) or [rangeStart] and [rangeEnd] (range
  /// mode). Disabled days among them are dropped.
  ///
  /// The calendar first shows [initialMonth], or else the month of the
  /// selection, or else the current month, kept within the bounds.
  ///
  /// [clock] tells the controller what day it is. It defaults to
  /// [DateTime.now]; pass your own in tests.
  FabrikCalendarController({
    this.selectionMode = FabrikCalendarSelectionMode.single,
    DateTime? firstDate,
    DateTime? lastDate,
    bool Function(DateTime day)? isDayEnabled,
    DateTime? initialMonth,
    DateTime? selectedDate,
    Iterable<DateTime> selectedDates = const [],
    DateTime? rangeStart,
    DateTime? rangeEnd,
    DateTime Function()? clock,
  }) : firstDate = firstDate == null ? null : dateOnly(firstDate),
       lastDate = lastDate == null ? null : dateOnly(lastDate),
       _isDayEnabled = isDayEnabled,
       _clock = clock ?? DateTime.now {
    if (this.firstDate != null &&
        this.lastDate != null &&
        compareDays(this.firstDate!, this.lastDate!) > 0) {
      throw ArgumentError(
        'firstDate (${this.firstDate}) is after lastDate (${this.lastDate}). '
        'Swap them or remove one.',
      );
    }

    switch (selectionMode) {
      case FabrikCalendarSelectionMode.single:
        if (selectedDate != null && isEnabled(selectedDate)) {
          _selected.add(dateOnly(selectedDate));
        }
      case FabrikCalendarSelectionMode.multiple:
        _selected.addAll(selectedDates.where(isEnabled).map(dateOnly));
      case FabrikCalendarSelectionMode.range:
        if (rangeStart != null) {
          _setRange(rangeStart, rangeEnd);
        }
    }

    final anchor = initialMonth ?? _firstSelected ?? today;
    _month = _clampMonth(FabrikCalendarMonth.of(anchor));
  }

  /// How a selected day changes the selection.
  final FabrikCalendarSelectionMode selectionMode;

  /// The earliest day that can be selected, if any.
  final DateTime? firstDate;

  /// The latest day that can be selected, if any.
  final DateTime? lastDate;

  final bool Function(DateTime day)? _isDayEnabled;
  final DateTime Function() _clock;

  final Set<DateTime> _selected = {};
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  late FabrikCalendarMonth _month;

  /// Today, at local midnight.
  DateTime get today => dateOnly(_clock());

  // Month ------------------------------------------------------------------

  /// The month the calendar shows.
  FabrikCalendarMonth get month => _month;

  /// Shows [month], or the nearest month within [firstDate] and [lastDate].
  void showMonth(FabrikCalendarMonth month) {
    final clamped = _clampMonth(month);
    if (clamped == _month) return;
    _month = clamped;
    notifyListeners();
  }

  /// Shows the next month, if [lastDate] allows it.
  void showNextMonth() => showMonth(_month.next);

  /// Shows the previous month, if [firstDate] allows it.
  void showPreviousMonth() => showMonth(_month.previous);

  /// Whether [showNextMonth] would change the month.
  bool get canShowNextMonth =>
      lastDate == null || _month.isBefore(FabrikCalendarMonth.of(lastDate!));

  /// Whether [showPreviousMonth] would change the month.
  bool get canShowPreviousMonth =>
      firstDate == null || _month.isAfter(FabrikCalendarMonth.of(firstDate!));

  FabrikCalendarMonth _clampMonth(FabrikCalendarMonth month) {
    if (firstDate != null) {
      final first = FabrikCalendarMonth.of(firstDate!);
      if (month.isBefore(first)) return first;
    }
    if (lastDate != null) {
      final last = FabrikCalendarMonth.of(lastDate!);
      if (month.isAfter(last)) return last;
    }
    return month;
  }

  // Selection --------------------------------------------------------------

  /// The selected day in single mode, or `null`.
  DateTime? get selectedDate =>
      selectionMode == FabrikCalendarSelectionMode.single
      ? _firstSelected
      : null;

  /// The selected days in multiple mode, earliest first.
  List<DateTime> get selectedDates => List.unmodifiable(
    selectionMode == FabrikCalendarSelectionMode.multiple
        ? (_selected.toList()..sort(compareDays))
        : const <DateTime>[],
  );

  /// The first day of the range in range mode, or `null`.
  DateTime? get rangeStart => _rangeStart;

  /// The last day of the range in range mode. It is `null` while the user
  /// has picked a start but no end yet.
  DateTime? get rangeEnd => _rangeEnd;

  DateTime? get _firstSelected => switch (selectionMode) {
    FabrikCalendarSelectionMode.range => _rangeStart,
    _ =>
      _selected.isEmpty ? null : (_selected.toList()..sort(compareDays)).first,
  };

  /// Whether [day] can be selected: it is within [firstDate] and [lastDate]
  /// and `isDayEnabled` accepts it.
  bool isEnabled(DateTime day) {
    if (firstDate != null && compareDays(day, firstDate!) < 0) return false;
    if (lastDate != null && compareDays(day, lastDate!) > 0) return false;
    return _isDayEnabled?.call(dateOnly(day)) ?? true;
  }

  /// Whether [day] is selected. In range mode this includes every day of the
  /// range.
  bool isSelected(DateTime day) => switch (selectionMode) {
    FabrikCalendarSelectionMode.range => isInRange(day),
    _ => _selected.contains(dateOnly(day)),
  };

  /// Whether [day] is within the selected range, ends included.
  bool isInRange(DateTime day) {
    final start = _rangeStart;
    if (start == null) return false;
    final end = _rangeEnd ?? start;
    return compareDays(day, start) >= 0 && compareDays(day, end) <= 0;
  }

  /// Applies a tap on [day] and returns whether the selection changed.
  ///
  /// Disabled days are ignored. Otherwise:
  ///
  /// * single mode selects [day];
  /// * multiple mode adds [day], or removes it if it was selected;
  /// * range mode starts a range, or ends the one that has a start. A day
  ///   before the start becomes the new start, and the old start becomes the
  ///   end. A range never contains a disabled day: if it would, [day] starts
  ///   a new range instead.
  bool select(DateTime day) {
    if (!isEnabled(day)) return false;
    final date = dateOnly(day);

    switch (selectionMode) {
      case FabrikCalendarSelectionMode.single:
        if (_selected.length == 1 && _selected.first == date) return false;
        _selected
          ..clear()
          ..add(date);
      case FabrikCalendarSelectionMode.multiple:
        if (!_selected.remove(date)) _selected.add(date);
      case FabrikCalendarSelectionMode.range:
        final start = _rangeStart;
        if (start == null || _rangeEnd != null) {
          _rangeStart = date;
          _rangeEnd = null;
        } else {
          _setRange(start, date);
        }
    }
    notifyListeners();
    return true;
  }

  /// Sets the range in range mode, in either order. With no [end], only the
  /// start is set.
  ///
  /// Throws if the range contains a disabled day, since the user could not
  /// select it.
  void selectRange(DateTime start, [DateTime? end]) {
    _assertMode(FabrikCalendarSelectionMode.range, 'selectRange');
    if (!_rangeIsEnabled(start, end ?? start)) {
      throw ArgumentError(
        'The range from $start to ${end ?? start} contains a disabled day. '
        'Check it against firstDate, lastDate and isDayEnabled first.',
      );
    }
    _setRange(start, end);
    notifyListeners();
  }

  /// Removes every selected day.
  void clearSelection() {
    if (_selected.isEmpty && _rangeStart == null) return;
    _selected.clear();
    _rangeStart = null;
    _rangeEnd = null;
    notifyListeners();
  }

  void _setRange(DateTime first, DateTime? second) {
    var start = dateOnly(first);
    var end = second == null ? null : dateOnly(second);
    if (end != null && compareDays(end, start) < 0) {
      (start, end) = (end, start);
    }
    if (_rangeIsEnabled(start, end ?? start)) {
      _rangeStart = start;
      _rangeEnd = end;
    } else if (second != null && isEnabled(second)) {
      _rangeStart = dateOnly(second);
      _rangeEnd = null;
    }
  }

  bool _rangeIsEnabled(DateTime start, DateTime end) {
    if (compareDays(end, start) < 0) (start, end) = (end, start);
    if (!isEnabled(start) || !isEnabled(end)) return false;
    if (_isDayEnabled == null) return true;
    for (
      var day = addDays(start, 1);
      compareDays(day, end) < 0;
      day = addDays(day, 1)
    ) {
      if (!isEnabled(day)) return false;
    }
    return true;
  }

  void _assertMode(FabrikCalendarSelectionMode mode, String method) {
    if (selectionMode != mode) {
      throw StateError(
        '$method needs selectionMode: $mode, but this controller uses '
        '$selectionMode.',
      );
    }
  }

  // Days -------------------------------------------------------------------

  /// The state of [day] when it is shown in the calendar for [month], which
  /// defaults to the month on show.
  FabrikCalendarDay dayState(DateTime day, {FabrikCalendarMonth? month}) {
    final inRange =
        selectionMode == FabrikCalendarSelectionMode.range && isInRange(day);
    final start = _rangeStart;
    final end = _rangeEnd ?? start;
    return FabrikCalendarDay(
      date: dateOnly(day),
      isOutside: !(month ?? _month).contains(day),
      isToday: isSameDay(day, today),
      isDisabled: !isEnabled(day),
      isSelected: isSelected(day),
      isRangeStart: inRange && isSameDay(day, start),
      isRangeEnd: inRange && _rangeEnd != null && isSameDay(day, end),
      isInRange: inRange,
    );
  }
}
