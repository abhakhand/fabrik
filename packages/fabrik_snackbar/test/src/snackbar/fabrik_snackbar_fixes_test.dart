import 'package:fabrik_snackbar/fabrik_snackbar.dart';
import 'package:fabrik_snackbar/src/snackbar/fabrik_snackbar_widget.dart';
// Kept until the material_ui migration; see AGENTS.md.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<BuildContext> pumpHost(WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(home: Scaffold(body: SizedBox.expand())),
  );
  return tester.element(find.byType(SizedBox));
}

void main() {
  testWidgets('a bottom snackbar sits above the on-screen keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);

    final context = await pumpHost(tester);
    FabrikSnackbar.info(context, message: 'Above the keyboard');
    await tester.pumpAndSettle();

    final bottom = tester.getRect(find.byType(FabrikSnackbarRow)).bottom;
    expect(bottom, lessThanOrEqualTo(800 - 300));

    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('a top snackbar ignores the keyboard', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);

    final context = await pumpHost(tester);
    FabrikSnackbar.info(
      context,
      message: 'Top',
      position: FabrikSnackbarPosition.top,
    );
    await tester.pumpAndSettle();

    expect(tester.getRect(find.byType(FabrikSnackbarRow)).top, lessThan(100));

    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('showProgressIndicator renders a bar that empties over time', (
    tester,
  ) async {
    final context = await pumpHost(tester);
    FabrikSnackbar.success(
      context,
      message: 'Uploading',
      durationInSeconds: 4,
      showProgressIndicator: true,
    );
    await tester.pump();

    final bar = find.byType(LinearProgressIndicator);
    expect(bar, findsOneWidget);
    expect(tester.widget<LinearProgressIndicator>(bar).value, 1.0);

    await tester.pump(const Duration(seconds: 2));
    expect(
      tester.widget<LinearProgressIndicator>(bar).value,
      closeTo(0.5, 0.01),
    );

    await tester.pumpAndSettle(const Duration(seconds: 3));
  });

  testWidgets('no progress bar by default', (tester) async {
    final context = await pumpHost(tester);
    FabrikSnackbar.success(context, message: 'Saved');
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsNothing);

    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('a preset with barrierBlur shows the barrier', (tester) async {
    final context = await pumpHost(tester);
    FabrikSnackbar.warning(context, message: 'Careful', barrierBlur: 4);
    await tester.pump();

    expect(find.byType(FabrikSnackbarBackgroundBlur), findsOneWidget);

    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('a preset without barrier options shows no barrier', (
    tester,
  ) async {
    final context = await pumpHost(tester);
    FabrikSnackbar.warning(context, message: 'Careful');
    await tester.pump();

    expect(find.byType(FabrikSnackbarBackgroundBlur), findsNothing);

    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  test('FabrikSnackbarConfig defaults come from FabrikSnackbarDefaults', () {
    const config = FabrikSnackbarConfig(message: 'x');
    expect(config.duration, FabrikSnackbarDefaults.defaultDuration);
    expect(
      config.backgroundColor,
      FabrikSnackbarDefaults.defaultBackgroundColor,
    );
    expect(config.borderRadius, FabrikSnackbarDefaults.defaultBorderRadius);
    expect(config.margin, FabrikSnackbarDefaults.defaultMargin);
    expect(config.padding, FabrikSnackbarDefaults.defaultPadding);
  });

  testWidgets('a long toast message wraps instead of overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final context = await pumpHost(tester);
    FabrikToast.show(
      context,
      message:
          'This toast message is far too long to fit on a single line '
          'of a narrow phone screen, so it has to wrap.',
      icon: Icons.info_outline,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    await tester.pumpAndSettle(const Duration(seconds: 3));
  });

  testWidgets('a bottom toast sits above the on-screen keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);

    final context = await pumpHost(tester);
    FabrikToast.show(context, message: 'Above the keyboard');
    await tester.pumpAndSettle();

    final bottom = tester.getRect(find.text('Above the keyboard')).bottom;
    expect(bottom, lessThanOrEqualTo(800 - 300));

    await tester.pumpAndSettle(const Duration(seconds: 3));
  });
}
