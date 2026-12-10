/// Date-only helpers shared by the calendar.
///
/// The calendar works with calendar days, not instants. Every date it returns
/// is local midnight, built from a year, month and day. Adding days goes
/// through the `DateTime(year, month, day + n)` constructor rather than adding
/// a [Duration], so daylight-saving changes cannot move a date to 23:00 on the
/// previous day.
library;

/// Returns local midnight of [date]'s calendar day.
///
/// The year, month and day are read as they are, so a UTC [date] keeps its
/// UTC calendar day instead of being converted to the local one.
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// Returns the calendar day [days] after [date] (or before, if negative).
DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

/// Whether [a] and [b] fall on the same calendar day.
bool isSameDay(DateTime? a, DateTime? b) {
  if (a == null || b == null) return false;
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// Compares [a] and [b] by calendar day only, ignoring the time of day.
int compareDays(DateTime a, DateTime b) {
  if (a.year != b.year) return a.year.compareTo(b.year);
  if (a.month != b.month) return a.month.compareTo(b.month);
  return a.day.compareTo(b.day);
}
