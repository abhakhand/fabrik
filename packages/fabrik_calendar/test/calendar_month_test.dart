import 'package:fabrik_calendar/fabrik_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FabrikCalendarMonth', () {
    test('rolls months outside 1-12 into the next or previous year', () {
      expect(FabrikCalendarMonth(2026, 13), FabrikCalendarMonth(2027, 1));
      expect(FabrikCalendarMonth(2026, 0), FabrikCalendarMonth(2025, 12));
      expect(FabrikCalendarMonth(2026, 12).next, FabrikCalendarMonth(2027, 1));
      expect(
        FabrikCalendarMonth(2026, 1).previous,
        FabrikCalendarMonth(2025, 12),
      );
      expect(
        FabrikCalendarMonth(2026, 11).add(-23),
        FabrikCalendarMonth(2024, 12),
      );
    });

    test('knows its first and last day, including leap years', () {
      expect(FabrikCalendarMonth(2028, 2).dayCount, 29);
      expect(FabrikCalendarMonth(2026, 2).dayCount, 28);
      expect(FabrikCalendarMonth(2026, 12).lastDay, DateTime(2026, 12, 31));
      expect(FabrikCalendarMonth(2026, 12).firstDay, DateTime(2026, 12));
    });

    test('compares months', () {
      final dec = FabrikCalendarMonth(2026, 12);
      expect(dec.isBefore(FabrikCalendarMonth(2027, 1)), isTrue);
      expect(dec.isAfter(FabrikCalendarMonth(2026, 11)), isTrue);
      expect(dec.contains(DateTime(2026, 12, 31, 23, 59)), isTrue);
      expect(dec.contains(DateTime(2027, 1, 1)), isFalse);
    });

    group('weeks', () {
      test('start on the given weekday, with days from the months around', () {
        final dec = FabrikCalendarMonth(2026, 12);

        final monday = dec.weeks(firstDayOfWeek: DateTime.monday);
        expect(monday.first.first, DateTime(2026, 11, 30));
        expect(monday.last.last, DateTime(2027, 1, 3));

        final sunday = dec.weeks(firstDayOfWeek: DateTime.sunday);
        expect(sunday.first.first, DateTime(2026, 11, 29));

        final saturday = dec.weeks(firstDayOfWeek: DateTime.saturday);
        expect(saturday.first.first, DateTime(2026, 11, 28));

        for (final weeks in [monday, sunday, saturday]) {
          expect(weeks.every((week) => week.length == 7), isTrue);
        }
      });

      test(
        'has no leading days when the month starts on the first weekday',
        () {
          // 1 February 2026 is a Sunday.
          final weeks = FabrikCalendarMonth(
            2026,
            2,
          ).weeks(firstDayOfWeek: DateTime.sunday);
          expect(weeks.first.first, DateTime(2026, 2, 1));
          expect(weeks, hasLength(4));
        },
      );

      test('always has six rows with sixWeeks', () {
        final weeks = FabrikCalendarMonth(
          2026,
          2,
        ).weeks(firstDayOfWeek: DateTime.sunday, sixWeeks: true);
        expect(weeks, hasLength(6));
        expect(weeks.last.last, DateTime(2026, 3, 14));
      });

      test('are all local midnights, one day apart, across DST changes', () {
        // March and October/November hold the DST changes in most zones.
        // Run with TZ=America/New_York or TZ=Europe/London to see the
        // change; the dates must be right in every zone.
        for (final month in [3, 4, 10, 11]) {
          final days = FabrikCalendarMonth(2026, month)
              .weeks(firstDayOfWeek: DateTime.monday, sixWeeks: true)
              .expand((week) => week)
              .toList();
          for (var i = 0; i < days.length; i++) {
            expect(days[i].hour, 0, reason: '${days[i]}');
            if (i > 0) {
              final previous = days[i - 1];
              expect(
                DateTime.utc(
                  days[i].year,
                  days[i].month,
                  days[i].day,
                ).difference(
                  DateTime.utc(previous.year, previous.month, previous.day),
                ),
                const Duration(days: 1),
              );
            }
          }
        }
      });

      test('reject a weekday outside 1-7 with a message naming the fix', () {
        expect(
          () => FabrikCalendarMonth(2026, 12).weeks(firstDayOfWeek: 0),
          throwsA(
            isA<ArgumentError>().having(
              (e) => e.message,
              'message',
              contains('DateTime.monday'),
            ),
          ),
        );
      });
    });
  });

  group('FabrikCalendarLocale', () {
    test('reads the first day of the week from the locale', () {
      expect(FabrikCalendarLocale('en_US').firstDayOfWeek, DateTime.sunday);
      expect(FabrikCalendarLocale('en-GB').firstDayOfWeek, DateTime.monday);
      expect(FabrikCalendarLocale('de').firstDayOfWeek, DateTime.monday);
      expect(FabrikCalendarLocale('ar_EG').firstDayOfWeek, DateTime.saturday);
    });

    test('falls back to the language, then to en', () {
      expect(FabrikCalendarLocale('zh_Hans_CN').name, 'zh_CN');
      expect(FabrikCalendarLocale('fr_XX').name, 'fr');
      expect(FabrikCalendarLocale('xx').name, 'en');
    });

    test('indexes weekday names by DateTime weekday', () {
      final names = FabrikCalendarLocale('en').shortWeekdayNames;
      expect(names[DateTime.monday], 'Mon');
      expect(names[DateTime.sunday], 'Sun');
    });

    test('formats months and full dates', () {
      final locale = FabrikCalendarLocale('en_US');
      expect(locale.formatMonth(DateTime(2026, 12)), 'December 2026');
      expect(
        locale.formatFullDate(DateTime(2026, 12, 10)),
        'Thursday, December 10, 2026',
      );
    });
  });
}
