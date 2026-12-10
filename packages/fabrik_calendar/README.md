# fabrik_calendar

A headless calendar for Flutter. It handles the parts calendars usually get
subtly wrong, and leaves the look to you:

- **The week starts where your users expect.** Monday in most of Europe,
  Sunday in the US, Saturday in parts of the Middle East, read from the
  locale.
- **Dates stay dates.** Days are calendar days at local midnight. Moving
  through a month never lands on 23:00 the day before when the clocks change.
- **Ranges behave.** Picking the end before the start swaps them, and a range
  never contains a disabled day.
- **Screen readers hear dates**, such as "Thursday, December 10, 2026,
  selected", not "10".

```dart
final controller = FabrikCalendarController(
  selectionMode: FabrikCalendarSelectionMode.range,
  firstDate: DateTime.now(),
  isDayEnabled: (day) => day.weekday != DateTime.sunday,
);

FabrikMonthView(
  controller: controller,
  dayBuilder: (context, day) => MyDay(day), // draw it your way
);
```

[![pub.dev](https://img.shields.io/pub/v/fabrik_calendar.svg)](https://pub.dev/packages/fabrik_calendar)
[![license](https://img.shields.io/github/license/abhakhand/fabrik)](https://github.com/abhakhand/fabrik/blob/main/LICENSE)
[![platform](https://img.shields.io/badge/platform-flutter-02569B.svg?logo=flutter)](https://flutter.dev)

---

## What's included

| API | What it does |
| --- | --- |
| **`FabrikCalendarController`** | Month on show, selection (single, multiple or range), `firstDate`, `lastDate`, `isDayEnabled` |
| **`FabrikMonthView`** | Draws a month with your builders, handles taps and screen reader labels |
| **`FabrikCalendarDay`** | What a day builder gets: `date`, `isToday`, `isSelected`, `isDisabled`, `isOutside`, `isRangeStart`, `isRangeEnd`, `isInRange` |
| **`FabrikCalendarMonth`** | A month and its weeks, from any first weekday |
| **`FabrikCalendarLocale`** | First day of the week and month and weekday names for a locale |

## Installation

```yaml
dependencies:
  fabrik_calendar: ^0.1.0
```

```dart
import 'package:fabrik_calendar/fabrik_calendar.dart';
```

## Quick start

Create a controller and keep it with your state, like a
`TextEditingController`:

```dart
final controller = FabrikCalendarController();

@override
void dispose() {
  controller.dispose();
  super.dispose();
}
```

Show it. Without builders, `FabrikMonthView` draws a plain calendar:

```dart
FabrikMonthView(
  controller: controller,
  onDaySelected: (day) => print('Picked $day'),
)
```

Read the selection from the controller, or listen to it:

```dart
controller.selectedDate;                // single mode
controller.selectedDates;               // multiple mode, earliest first
controller.rangeStart; controller.rangeEnd; // range mode
```

## Draw your own days

`dayBuilder` gets a `FabrikCalendarDay` and only needs to draw. Taps, the
week layout and screen reader labels are handled for you.

```dart
FabrikMonthView(
  controller: controller,
  dayBuilder: (context, day) {
    final colors = Theme.of(context).colorScheme;
    final isEnd = day.isRangeStart || day.isRangeEnd;
    return Container(
      margin: const EdgeInsets.all(4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isEnd ? colors.primary : null,
        border: day.isToday ? Border.all(color: colors.primary) : null,
      ),
      child: Text(
        '${day.date.day}',
        style: TextStyle(
          color: day.isDisabled
              ? colors.onSurface.withValues(alpha: 0.3)
              : isEnd
              ? colors.onPrimary
              : null,
        ),
      ),
    );
  },
)
```

Use `day.isInRange` to draw the band between the two ends. The example app
has a full range picker.

`headerBuilder` and `weekdayBuilder` replace the month title row and the
weekday names the same way.

## Selection modes

| Mode | A tap on a day… |
| --- | --- |
| `single` (default) | Selects it, replacing the previous day |
| `multiple` | Adds it, or removes it if it was selected |
| `range` | Starts a range, or ends the one that has a start. A day before the start becomes the new start. If the range would contain a disabled day, the tap starts a new range instead. |

Disabled days, outside `firstDate` and `lastDate` or rejected by
`isDayEnabled`, cannot be selected in any mode.

Set a selection from code with the constructor (`selectedDate`,
`selectedDates`, `rangeStart`, `rangeEnd`), `select(day)`,
`selectRange(start, end)` or `clearSelection()`.

## Locale

The view takes its locale from the app's `Localizations`, or from its
`locale` parameter. The locale decides:

- the first day of the week, unless you pass `firstDayOfWeek`;
- the month title (`December 2026`, `Dezember 2026`);
- the weekday names (`Mon`, `Mo.`);
- the screen reader label of each day.

Locales without their own data fall back to their language (`de_AT` to `de`),
then to English.

## Use the logic without the widget

The controller and `FabrikCalendarMonth` work without any widget, for a
custom layout or for tests:

```dart
final month = FabrikCalendarMonth(2026, 12);
for (final week in month.weeks(firstDayOfWeek: DateTime.monday)) {
  for (final date in week) {
    final day = controller.dayState(date, month: month);
    // day.isSelected, day.isDisabled, ...
  }
}
```

Pass `clock` to the controller to fix "today" in tests.

## Not included yet

Week and day views, events, swiping between months and keyboard navigation.
[Open an issue](https://github.com/abhakhand/fabrik/issues) if you need one of
them.

---

Part of [Fabrik](https://www.fabriktool.com), a set of independent Flutter
packages.
