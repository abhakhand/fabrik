import 'package:fabrik_utils/fabrik_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

void main() {
  group('UTC dates stay in UTC', () {
    final utc = DateTime.utc(2024, 6, 19, 14, 30);

    test('startOfDay', () {
      expect(utc.startOfDay, DateTime.utc(2024, 6, 19));
      expect(utc.startOfDay.isUtc, isTrue);
    });

    test('endOfDay', () {
      expect(utc.endOfDay, DateTime.utc(2024, 6, 19, 23, 59, 59, 999));
      expect(utc.endOfDay.isUtc, isTrue);
    });

    test('startOfWeek', () {
      expect(utc.startOfWeek, DateTime.utc(2024, 6, 17));
      expect(utc.startOfWeek.isUtc, isTrue);
    });

    test('local dates stay local', () {
      final local = DateTime(2024, 6, 19, 14, 30);
      expect(local.startOfDay.isUtc, isFalse);
      expect(local.endOfDay.isUtc, isFalse);
      expect(local.startOfWeek.isUtc, isFalse);
    });
  });

  group('relative day checks use the local calendar', () {
    test('a UTC timestamp for right now is today', () {
      expect(DateTime.now().toUtc().isToday, isTrue);
    });

    test('isTomorrow and isYesterday cover the whole calendar day', () {
      final now = DateTime.now();
      expect(DateTime(now.year, now.month, now.day + 1).isTomorrow, isTrue);
      expect(
        DateTime(now.year, now.month, now.day + 1, 23, 59).isTomorrow,
        isTrue,
      );
      expect(DateTime(now.year, now.month, now.day - 1).isYesterday, isTrue);
      expect(
        DateTime(now.year, now.month, now.day - 1, 23, 59).isYesterday,
        isTrue,
      );
      expect(DateTime(now.year, now.month, now.day + 2).isTomorrow, isFalse);
    });
  });

  group('ISO strings ignore the locale', () {
    late String? previousLocale;

    setUp(() async {
      previousLocale = Intl.defaultLocale;
      await initializeDateFormatting('ar_EG');
      Intl.defaultLocale = 'ar_EG';
    });

    tearDown(() => Intl.defaultLocale = previousLocale);

    test('isoDate uses ASCII digits', () {
      expect(DateTime(2024, 5, 3, 9, 7).isoDate, '2024-05-03');
    });

    test('isoDateTime uses ASCII digits', () {
      expect(DateTime(2024, 5, 3, 9, 7).isoDateTime, '2024-05-03T09:07');
    });

    test('years below 1000 are zero-padded', () {
      expect(DateTime(987, 1, 2).isoDate, '0987-01-02');
    });
  });
}
