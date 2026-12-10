import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// Locale data the calendar needs: the first day of the week and the names
/// of months and weekdays.
///
/// The data comes from `intl`, which follows the Unicode CLDR. Unknown
/// locales fall back to their language (`de_AT` to `de`), then to `en`.
class FabrikCalendarLocale {
  FabrikCalendarLocale._(this.name);

  /// Returns the data for [locale], such as `en_US`, `en-GB` or `ar`.
  factory FabrikCalendarLocale(String locale) {
    // Loads every locale's date data. It runs synchronously, despite the
    // Future, and repeating it is harmless.
    initializeDateFormatting();
    return FabrikCalendarLocale._(_resolve(locale));
  }

  /// The `intl` locale name that was resolved, such as `en_US` or `de`.
  final String name;

  /// The first day of the week, as a [DateTime] weekday constant:
  /// [DateTime.monday] in most of Europe, [DateTime.sunday] in the US,
  /// [DateTime.saturday] in parts of the Middle East.
  int get firstDayOfWeek =>
      DateFormat(null, name).dateSymbols.FIRSTDAYOFWEEK + 1;

  /// Short weekday names, indexed by [DateTime] weekday constant
  /// (`weekdayNames[DateTime.monday]` is `Mon` in English). Index 0 is unused.
  List<String> get shortWeekdayNames {
    final names = DateFormat(null, name).dateSymbols.STANDALONESHORTWEEKDAYS;
    // intl lists Sunday first; DateTime.sunday is 7.
    return ['', ...names.sublist(1), names.first];
  }

  /// The month and year, such as `December 2026`.
  String formatMonth(DateTime month) => DateFormat.yMMMM(name).format(month);

  /// The full date, such as `Thursday, December 10, 2026`, for screen readers.
  String formatFullDate(DateTime date) =>
      DateFormat.yMMMMEEEEd(name).format(date);

  static String _resolve(String locale) {
    final canonical = Intl.canonicalizedLocale(locale.replaceAll('-', '_'));
    final parts = canonical.split('_');
    final candidates = [
      canonical,
      if (parts.length > 2) '${parts.first}_${parts.last}',
      parts.first,
    ];
    for (final candidate in candidates) {
      if (DateFormat.localeExists(candidate)) return candidate;
    }
    return 'en';
  }
}
