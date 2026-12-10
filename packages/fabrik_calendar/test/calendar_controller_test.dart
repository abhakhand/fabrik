import 'package:fabrik_calendar/fabrik_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = DateTime(2026, 12, 10, 15, 30);
DateTime _clock() => _today;

FabrikCalendarController _controller({
  FabrikCalendarSelectionMode mode = FabrikCalendarSelectionMode.single,
  DateTime? firstDate,
  DateTime? lastDate,
  bool Function(DateTime)? isDayEnabled,
}) => FabrikCalendarController(
  selectionMode: mode,
  firstDate: firstDate,
  lastDate: lastDate,
  isDayEnabled: isDayEnabled,
  clock: _clock,
);

void main() {
  group('month', () {
    test('starts on the current month', () {
      final controller = _controller();
      expect(controller.month, FabrikCalendarMonth(2026, 12));
      expect(controller.today, DateTime(2026, 12, 10));
    });

    test('starts on the month of the initial selection', () {
      final controller = FabrikCalendarController(
        selectedDate: DateTime(2027, 3, 5),
        clock: _clock,
      );
      expect(controller.month, FabrikCalendarMonth(2027, 3));
    });

    test('stays within firstDate and lastDate', () {
      final controller = _controller(
        firstDate: DateTime(2026, 11, 15),
        lastDate: DateTime(2027, 1, 20),
      );
      expect(controller.canShowPreviousMonth, isTrue);
      controller.showPreviousMonth();
      expect(controller.month, FabrikCalendarMonth(2026, 11));
      expect(controller.canShowPreviousMonth, isFalse);
      controller.showPreviousMonth();
      expect(controller.month, FabrikCalendarMonth(2026, 11));

      controller.showMonth(FabrikCalendarMonth(2030, 1));
      expect(controller.month, FabrikCalendarMonth(2027, 1));
      expect(controller.canShowNextMonth, isFalse);
    });

    test('notifies only when the month changes', () {
      final controller = _controller(lastDate: DateTime(2026, 12, 31));
      var calls = 0;
      controller.addListener(() => calls++);
      controller.showNextMonth();
      expect(calls, 0);
      controller.showPreviousMonth();
      expect(calls, 1);
    });

    test('rejects firstDate after lastDate', () {
      expect(
        () => _controller(firstDate: DateTime(2027), lastDate: DateTime(2026)),
        throwsArgumentError,
      );
    });
  });

  group('single selection', () {
    test('replaces the selected day and ignores the time of day', () {
      final controller = _controller();
      expect(controller.select(DateTime(2026, 12, 3, 18)), isTrue);
      expect(controller.selectedDate, DateTime(2026, 12, 3));
      expect(controller.select(DateTime(2026, 12, 4)), isTrue);
      expect(controller.selectedDate, DateTime(2026, 12, 4));
      expect(controller.isSelected(DateTime(2026, 12, 3)), isFalse);
      expect(controller.select(DateTime(2026, 12, 4, 9)), isFalse);
    });

    test('keeps the calendar day of a UTC date', () {
      final controller = _controller();
      controller.select(DateTime.utc(2026, 12, 3, 23, 30));
      expect(controller.selectedDate, DateTime(2026, 12, 3));
      expect(controller.selectedDate!.isUtc, isFalse);
    });

    test('ignores disabled days', () {
      final controller = _controller(
        firstDate: DateTime(2026, 12, 5),
        isDayEnabled: (day) => day.weekday != DateTime.sunday,
      );
      expect(controller.select(DateTime(2026, 12, 4)), isFalse);
      expect(controller.select(DateTime(2026, 12, 6)), isFalse); // Sunday
      expect(controller.selectedDate, isNull);
    });

    test('drops a disabled initial selection', () {
      final controller = FabrikCalendarController(
        selectedDate: DateTime(2026, 1, 1),
        firstDate: DateTime(2026, 6, 1),
        clock: _clock,
      );
      expect(controller.selectedDate, isNull);
    });
  });

  group('multiple selection', () {
    test('toggles days and lists them in order', () {
      final controller = _controller(
        mode: FabrikCalendarSelectionMode.multiple,
      );
      controller
        ..select(DateTime(2026, 12, 9))
        ..select(DateTime(2026, 12, 2))
        ..select(DateTime(2026, 12, 5));
      expect(controller.selectedDates, [
        DateTime(2026, 12, 2),
        DateTime(2026, 12, 5),
        DateTime(2026, 12, 9),
      ]);
      controller.select(DateTime(2026, 12, 5, 12));
      expect(controller.selectedDates, [
        DateTime(2026, 12, 2),
        DateTime(2026, 12, 9),
      ]);
      expect(controller.selectedDate, isNull);
    });
  });

  group('range selection', () {
    late FabrikCalendarController controller;
    setUp(
      () => controller = _controller(mode: FabrikCalendarSelectionMode.range),
    );

    test('picks a start, then an end', () {
      controller.select(DateTime(2026, 12, 3));
      expect(controller.rangeStart, DateTime(2026, 12, 3));
      expect(controller.rangeEnd, isNull);

      controller.select(DateTime(2026, 12, 8));
      expect(controller.rangeEnd, DateTime(2026, 12, 8));
      expect(controller.isInRange(DateTime(2026, 12, 5)), isTrue);
      expect(controller.isInRange(DateTime(2026, 12, 9)), isFalse);
    });

    test('swaps a range picked backwards', () {
      controller
        ..select(DateTime(2026, 12, 8))
        ..select(DateTime(2026, 12, 3));
      expect(controller.rangeStart, DateTime(2026, 12, 3));
      expect(controller.rangeEnd, DateTime(2026, 12, 8));
    });

    test('allows a one-day range', () {
      controller
        ..select(DateTime(2026, 12, 8))
        ..select(DateTime(2026, 12, 8));
      expect(controller.rangeStart, DateTime(2026, 12, 8));
      expect(controller.rangeEnd, DateTime(2026, 12, 8));
    });

    test('starts a new range after a complete one', () {
      controller
        ..select(DateTime(2026, 12, 3))
        ..select(DateTime(2026, 12, 8))
        ..select(DateTime(2026, 12, 20));
      expect(controller.rangeStart, DateTime(2026, 12, 20));
      expect(controller.rangeEnd, isNull);
    });

    test('spans months and DST changes', () {
      controller
        ..select(DateTime(2026, 10, 20))
        ..select(DateTime(2026, 11, 10));
      expect(controller.isInRange(DateTime(2026, 10, 25)), isTrue);
      expect(controller.isInRange(DateTime(2026, 11, 1)), isTrue);
    });

    test('never contains a disabled day', () {
      final booked = DateTime(2026, 12, 6);
      controller = _controller(
        mode: FabrikCalendarSelectionMode.range,
        isDayEnabled: (day) => day != booked,
      );
      controller
        ..select(DateTime(2026, 12, 3))
        ..select(DateTime(2026, 12, 9));
      // The range would cross the booked day, so the tap starts a new one.
      expect(controller.rangeStart, DateTime(2026, 12, 9));
      expect(controller.rangeEnd, isNull);

      expect(
        () => controller.selectRange(
          DateTime(2026, 12, 1),
          DateTime(2026, 12, 10),
        ),
        throwsArgumentError,
      );
    });

    test('selectRange sets both ends in either order', () {
      controller.selectRange(DateTime(2026, 12, 20), DateTime(2026, 12, 10));
      expect(controller.rangeStart, DateTime(2026, 12, 10));
      expect(controller.rangeEnd, DateTime(2026, 12, 20));
    });

    test('selectRange needs range mode', () {
      expect(
        () => _controller().selectRange(DateTime(2026, 12, 1)),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('FabrikCalendarSelectionMode.range'),
          ),
        ),
      );
    });
  });

  test('clearSelection removes everything and notifies once', () {
    final controller = _controller(mode: FabrikCalendarSelectionMode.range)
      ..selectRange(DateTime(2026, 12, 1), DateTime(2026, 12, 4));
    var calls = 0;
    controller.addListener(() => calls++);
    controller
      ..clearSelection()
      ..clearSelection();
    expect(controller.rangeStart, isNull);
    expect(calls, 1);
  });

  group('dayState', () {
    test('describes a range', () {
      final controller = _controller(mode: FabrikCalendarSelectionMode.range)
        ..selectRange(DateTime(2026, 12, 9), DateTime(2026, 12, 12));

      final start = controller.dayState(DateTime(2026, 12, 9));
      expect(start.isRangeStart, isTrue);
      expect(start.isRangeEnd, isFalse);
      expect(start.isInRange, isTrue);
      expect(start.isSelected, isTrue);

      final middle = controller.dayState(DateTime(2026, 12, 10));
      expect(middle.isRangeStart || middle.isRangeEnd, isFalse);
      expect(middle.isInRange, isTrue);
      expect(middle.isToday, isTrue);

      expect(controller.dayState(DateTime(2026, 12, 12)).isRangeEnd, isTrue);
    });

    test('marks only the start while the end is missing', () {
      final controller = _controller(mode: FabrikCalendarSelectionMode.range)
        ..select(DateTime(2026, 12, 9));
      final day = controller.dayState(DateTime(2026, 12, 9));
      expect(day.isRangeStart, isTrue);
      expect(day.isRangeEnd, isFalse);
    });

    test('marks outside and disabled days', () {
      final controller = _controller(lastDate: DateTime(2026, 12, 20));
      expect(controller.dayState(DateTime(2026, 11, 30)).isOutside, isTrue);
      expect(controller.dayState(DateTime(2026, 12, 21)).isDisabled, isTrue);
      expect(controller.dayState(DateTime(2026, 12, 21)).isOutside, isFalse);
    });
  });
}
