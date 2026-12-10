# Changelog

## 0.1.0

Initial release.

- `FabrikCalendarController` holds the month on show and the selection
  (single, multiple or range), with `firstDate`, `lastDate` and
  `isDayEnabled`. A range never contains a disabled day.
- `FabrikCalendarMonth` lays out the weeks of a month from any first weekday,
  optionally always six weeks.
- `FabrikMonthView` draws a month with your `dayBuilder`, `headerBuilder` and
  `weekdayBuilder`, and handles taps and screen reader labels.
- `FabrikCalendarLocale` reads the first day of the week and month and
  weekday names from the locale.
- Dates are calendar days at local midnight, so daylight-saving changes and
  UTC inputs cannot shift them.
