import 'package:fabrik_calendar/fabrik_calendar.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

DateTime _clock() => DateTime(2026, 12, 10);

Widget _app(Widget child, {Locale locale = const Locale('en', 'US')}) =>
    Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: DefaultTextStyle(
          style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
          child: Align(alignment: Alignment.topCenter, child: child),
        ),
      ),
    );

void main() {
  testWidgets('shows six weeks starting on the locale\'s first weekday', (
    tester,
  ) async {
    final controller = FabrikCalendarController(clock: _clock);
    final days = <DateTime>[];
    await tester.pumpWidget(
      _app(
        FabrikMonthView(
          controller: controller,
          dayBuilder: (context, day) {
            days.add(day.date);
            return Text('${day.date.day}');
          },
        ),
      ),
    );

    expect(find.text('December 2026'), findsOneWidget);
    expect(days, hasLength(42));
    expect(days.first, DateTime(2026, 11, 29)); // Sunday, for en_US
    expect(find.text('Sun'), findsOneWidget);
  });

  testWidgets('uses Monday for a German locale', (tester) async {
    final controller = FabrikCalendarController(clock: _clock);
    DateTime? first;
    await tester.pumpWidget(
      _app(
        FabrikMonthView(
          controller: controller,
          dayBuilder: (context, day) {
            first ??= day.date;
            return Text('${day.date.day}');
          },
        ),
        locale: const Locale('de', 'DE'),
      ),
    );
    expect(first, DateTime(2026, 11, 30));
    expect(find.text('Dezember 2026'), findsOneWidget);
  });

  testWidgets('selects a tapped day and reports it', (tester) async {
    final controller = FabrikCalendarController(clock: _clock);
    DateTime? reported;
    await tester.pumpWidget(
      _app(
        FabrikMonthView(
          controller: controller,
          showOutsideDays: false,
          onDaySelected: (day) => reported = day,
        ),
      ),
    );

    await tester.tap(find.text('15'));
    expect(controller.selectedDate, DateTime(2026, 12, 15));
    expect(reported, DateTime(2026, 12, 15));
  });

  testWidgets('ignores taps on disabled days', (tester) async {
    final controller = FabrikCalendarController(
      clock: _clock,
      lastDate: DateTime(2026, 12, 20),
    );
    var reported = false;
    await tester.pumpWidget(
      _app(
        FabrikMonthView(
          controller: controller,
          showOutsideDays: false,
          onDaySelected: (_) => reported = true,
        ),
      ),
    );

    await tester.tap(find.text('24'));
    expect(controller.selectedDate, isNull);
    expect(reported, isFalse);
  });

  testWidgets('changes month from the header', (tester) async {
    final controller = FabrikCalendarController(clock: _clock);
    await tester.pumpWidget(_app(FabrikMonthView(controller: controller)));

    await tester.tap(find.text('›'));
    await tester.pump();
    expect(find.text('January 2027'), findsOneWidget);

    await tester.tap(find.text('‹'));
    await tester.tap(find.text('‹'));
    await tester.pump();
    expect(find.text('November 2026'), findsOneWidget);
  });

  testWidgets('gives each day a full date for screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = FabrikCalendarController(
      clock: _clock,
      selectedDate: DateTime(2026, 12, 10),
      lastDate: DateTime(2026, 12, 20),
    );
    await tester.pumpWidget(_app(FabrikMonthView(controller: controller)));

    expect(
      tester.getSemantics(find.bySemanticsLabel('Thursday, December 10, 2026')),
      matchesSemantics(
        label: 'Thursday, December 10, 2026',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Thursday, December 24, 2026')),
      matchesSemantics(
        label: 'Thursday, December 24, 2026',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        hasSelectedState: true,
      ),
    );
    semantics.dispose();
  });
}
