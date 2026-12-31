import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosil_bozor/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Real letters, so that text takes the space it takes on a phone.
Future<void> loadFonts() async {
  final inter = FontLoader('Inter')
    ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf'));
  await inter.load();
}

void phone(WidgetTester tester, {Size size = const Size(390, 844), double text = 1}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}

/// Scrolls to the words from the top if they are not built yet, then presses them.
Future<void> press(WidgetTester tester, String label) async {
  if (find.text(label).evaluate().isEmpty) {
    final list = find.byType(Scrollable).first;
    tester.state<ScrollableState>(list).position.jumpTo(0);
    await tester.pumpAndSettle();
    if (find.text(label).evaluate().isEmpty) {
      await tester.scrollUntilVisible(find.text(label), 100, scrollable: list);
    }
  }
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> back(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

/// Types into the form field the backend calls [name].
Future<void> fill(WidgetTester tester, String name, String words) async {
  final field = find.byKey(ValueKey(name));
  await tester.ensureVisible(field);
  await tester.enterText(field, words);
  await tester.pumpAndSettle();
}

Future<void> choose(WidgetTester tester, String name, String option) async {
  final field = find.byKey(ValueKey(name));
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.tap(field);
  await tester.pumpAndSettle();
  await press(tester, option);
}

/// A listing in the market, not the round picture of the same product above it.
Finder listed(String title) =>
    find.byWidgetPredicate((widget) => widget is Text && widget.data == title && widget.style == Hosil.itemTitle);
