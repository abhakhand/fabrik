import 'package:fabrik_calendar/fabrik_calendar.dart';
// Kept until the material_ui migration; see AGENTS.md.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() => runApp(const CalendarExampleApp());

class CalendarExampleApp extends StatelessWidget {
  const CalendarExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'fabrik_calendar',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      // Change the locale to see the week start and names follow it, for
      // example Locale('de') or Locale('ar').
      locale: const Locale('en', 'GB'),
      supportedLocales: const [Locale('en', 'GB'), Locale('de'), Locale('ar')],
      // Kept until the material_ui migration; see AGENTS.md.
      // ignore: deprecated_member_use
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const CalendarExamplePage(),
    );
  }
}

class CalendarExamplePage extends StatefulWidget {
  const CalendarExamplePage({super.key});

  @override
  State<CalendarExamplePage> createState() => _CalendarExamplePageState();
}

class _CalendarExamplePageState extends State<CalendarExamplePage> {
  final _booking = FabrikCalendarController(
    selectionMode: FabrikCalendarSelectionMode.range,
    firstDate: DateTime.now(),
    lastDate: DateTime.now().add(const Duration(days: 365)),
    isDayEnabled: (day) => day.weekday != DateTime.sunday,
  );

  final _plain = FabrikCalendarController();

  @override
  void dispose() {
    _booking.dispose();
    _plain.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('fabrik_calendar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Book a stay', style: Theme.of(context).textTheme.titleMedium),
          const Text('Closed on Sundays. A stay cannot include one.'),
          const SizedBox(height: 8),
          FabrikMonthView(controller: _booking, dayBuilder: _bookingDay),
          ListenableBuilder(
            listenable: _booking,
            builder: (context, _) => Text(_summary()),
          ),
          const Divider(height: 48),
          Text('Default look', style: Theme.of(context).textTheme.titleMedium),
          FabrikMonthView(controller: _plain),
        ],
      ),
    );
  }

  String _summary() {
    final start = _booking.rangeStart;
    final end = _booking.rangeEnd;
    final format = MaterialLocalizations.of(context).formatMediumDate;
    if (start == null) return 'Pick the first day.';
    if (end == null) return 'From ${format(start)}. Now pick the last day.';
    // Count calendar days in UTC: across a DST change, two local midnights
    // can be 23 hours apart, and inDays would round that down.
    final days =
        DateTime.utc(
          end.year,
          end.month,
          end.day,
        ).difference(DateTime.utc(start.year, start.month, start.day)).inDays +
        1;
    return '${format(start)} to ${format(end)}: $days days';
  }

  Widget _bookingDay(BuildContext context, FabrikCalendarDay day) {
    final colors = Theme.of(context).colorScheme;
    final isEnd = day.isRangeStart || day.isRangeEnd;

    // The band behind a complete range, cut off at its ends.
    final hasBand =
        day.isInRange &&
        _booking.rangeEnd != null &&
        !(day.isRangeStart && day.isRangeEnd);
    final band = hasBand
        ? Container(
            margin: EdgeInsetsDirectional.only(
              start: day.isRangeStart ? 24 : 0,
              end: day.isRangeEnd ? 24 : 0,
            ),
            color: colors.primaryContainer,
          )
        : null;

    return Opacity(
      opacity: day.isOutside ? 0.4 : 1,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ?band,
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isEnd ? colors.primary : null,
              border: day.isToday && !isEnd
                  ? Border.all(color: colors.primary)
                  : null,
            ),
            child: Text(
              '${day.date.day}',
              style: TextStyle(
                color: isEnd
                    ? colors.onPrimary
                    : day.isDisabled
                    ? colors.onSurface.withValues(alpha: 0.3)
                    : colors.onSurface,
                decoration: day.isDisabled && !day.isOutside
                    ? TextDecoration.lineThrough
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
