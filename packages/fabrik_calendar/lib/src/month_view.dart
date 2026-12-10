import 'package:flutter/widgets.dart';

import 'calendar_controller.dart';
import 'calendar_day.dart';
import 'calendar_locale.dart';

/// Builds one day of a [FabrikMonthView].
typedef FabrikCalendarDayBuilder =
    Widget Function(BuildContext context, FabrikCalendarDay day);

/// Builds the header above the weekday names, usually the month name and
/// buttons to change month.
typedef FabrikCalendarHeaderBuilder =
    Widget Function(
      BuildContext context,
      FabrikCalendarController controller,
      FabrikCalendarLocale locale,
    );

/// Builds the name of a weekday above its column. [weekday] is a [DateTime]
/// weekday constant and [label] its short name in the calendar's locale.
typedef FabrikCalendarWeekdayBuilder =
    Widget Function(BuildContext context, int weekday, String label);

/// A month of days, drawn by your builders and driven by a
/// [FabrikCalendarController].
///
/// ```dart
/// FabrikMonthView(
///   controller: controller,
///   dayBuilder: (context, day) => Center(
///     child: Text(
///       '${day.date.day}',
///       style: TextStyle(
///         color: day.isSelected ? Colors.white : null,
///       ),
///     ),
///   ),
/// )
/// ```
///
/// The view handles taps, the week layout for the locale and the screen
/// reader labels. Without builders it draws a plain calendar, enough to try
/// it out.
///
/// The locale comes from [locale], or else the app's `Localizations`, or
/// else `en`. It sets the first day of the week, unless you pass
/// [firstDayOfWeek], and the month and weekday names.
class FabrikMonthView extends StatelessWidget {
  /// Creates a month view.
  const FabrikMonthView({
    super.key,
    required this.controller,
    this.dayBuilder,
    this.headerBuilder,
    this.weekdayBuilder,
    this.onDaySelected,
    this.locale,
    this.firstDayOfWeek,
    this.sixWeeks = true,
    this.showOutsideDays = true,
    this.dayHeight = 48,
  });

  /// Holds the month on show and the selection.
  final FabrikCalendarController controller;

  /// Draws each day. The view already handles taps and screen reader labels,
  /// so the builder only needs to draw.
  final FabrikCalendarDayBuilder? dayBuilder;

  /// Draws the header. Pass a builder that returns `SizedBox.shrink()` to
  /// hide it.
  final FabrikCalendarHeaderBuilder? headerBuilder;

  /// Draws the weekday names. Pass a builder that returns
  /// `SizedBox.shrink()` to hide them.
  final FabrikCalendarWeekdayBuilder? weekdayBuilder;

  /// Called after a tap changes the selection, with the tapped day.
  final ValueChanged<DateTime>? onDaySelected;

  /// The locale for the week layout and names. Defaults to the app's locale.
  final Locale? locale;

  /// The first day of the week, as a [DateTime] weekday constant such as
  /// [DateTime.monday]. Defaults to the locale's.
  final int? firstDayOfWeek;

  /// Whether to always show six weeks, so the view keeps the same height
  /// from month to month.
  final bool sixWeeks;

  /// Whether to show the days of the previous and next months that share a
  /// week with this one. Hidden days leave an empty cell.
  final bool showOutsideDays;

  /// The height of each row of days. The default, 48, is the smallest
  /// comfortable tap target.
  final double dayHeight;

  @override
  Widget build(BuildContext context) {
    final appLocale = locale ?? Localizations.maybeLocaleOf(context);
    final calendarLocale = FabrikCalendarLocale(appLocale?.toString() ?? 'en');
    final weekStart = firstDayOfWeek ?? calendarLocale.firstDayOfWeek;
    final weekdayNames = calendarLocale.shortWeekdayNames;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final weeks = controller.month.weeks(
          firstDayOfWeek: weekStart,
          sixWeeks: sixWeeks,
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            (headerBuilder ?? _defaultHeader)(
              context,
              controller,
              calendarLocale,
            ),
            ExcludeSemantics(
              child: Row(
                children: [
                  for (final day in weeks.first)
                    Expanded(
                      child: (weekdayBuilder ?? _defaultWeekday)(
                        context,
                        day.weekday,
                        weekdayNames[day.weekday],
                      ),
                    ),
                ],
              ),
            ),
            for (final week in weeks)
              SizedBox(
                height: dayHeight,
                child: Row(
                  children: [
                    for (final date in week)
                      Expanded(
                        child: _buildDay(
                          context,
                          controller.dayState(date),
                          calendarLocale,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildDay(
    BuildContext context,
    FabrikCalendarDay day,
    FabrikCalendarLocale locale,
  ) {
    if (day.isOutside && !showOutsideDays) return const SizedBox.shrink();

    void onTap() {
      if (controller.select(day.date)) onDaySelected?.call(day.date);
    }

    return Semantics(
      container: true,
      button: true,
      enabled: !day.isDisabled,
      selected: day.isSelected,
      label: locale.formatFullDate(day.date),
      onTap: day.isDisabled ? null : onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: day.isDisabled ? null : onTap,
        child: (dayBuilder ?? _defaultDay)(context, day),
      ),
    );
  }
}

Widget _defaultHeader(
  BuildContext context,
  FabrikCalendarController controller,
  FabrikCalendarLocale locale,
) {
  Widget arrow(String symbol, String label, VoidCallback? onTap) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox.square(
        dimension: 48,
        child: Center(
          child: Opacity(opacity: onTap == null ? 0.3 : 1, child: Text(symbol)),
        ),
      ),
    ),
  );

  return Row(
    children: [
      arrow(
        '‹',
        'Previous month',
        controller.canShowPreviousMonth ? controller.showPreviousMonth : null,
      ),
      Expanded(
        child: Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            locale.formatMonth(controller.month.firstDay),
            textAlign: TextAlign.center,
          ),
        ),
      ),
      arrow(
        '›',
        'Next month',
        controller.canShowNextMonth ? controller.showNextMonth : null,
      ),
    ],
  );
}

Widget _defaultWeekday(BuildContext context, int weekday, String label) =>
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Opacity(
        opacity: 0.6,
        child: Text(label, textAlign: TextAlign.center),
      ),
    );

Widget _defaultDay(BuildContext context, FabrikCalendarDay day) {
  final color =
      DefaultTextStyle.of(context).style.color ?? const Color(0xFF000000);
  return Center(
    child: Opacity(
      opacity: day.isDisabled ? 0.3 : (day.isOutside ? 0.5 : 1),
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: day.isSelected ? color.withValues(alpha: 0.15) : null,
          border: day.isToday ? Border.all(color: color) : null,
        ),
        child: Text('${day.date.day}'),
      ),
    ),
  );
}
