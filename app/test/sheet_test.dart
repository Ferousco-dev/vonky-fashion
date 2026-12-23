import 'package:flutter/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/core/layout/choices.dart';
import 'package:vonky_measure/core/layout/sheet.dart';

/// These are about the phone's sheets, so the test screen is a phone's.
Future<void> phone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  String? picked = 'not asked';

  Widget app({bool calm = false}) => MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: calm),
      child: child!,
    ),
    home: Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => showSheet<void>(
            context,
            Builder(
              builder: (sheet) => TextButton(
                onPressed: () async => picked = await showChoices<String>(
                  sheet,
                  title: 'Pick one',
                  choices: const [
                    (label: 'First', icon: Icons.add, value: 'first'),
                    (label: 'Second', icon: Icons.remove, value: 'second'),
                  ],
                ),
                child: const Text('open second'),
              ),
            ),
          ),
          child: const Text('open first'),
        ),
      ),
    ),
  );

  setUp(() => picked = 'not asked');

  testWidgets('the page steps back under a sheet and returns after', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(app());
    expect(behindSheet.value, 0);
    await tester.tap(find.text('open first'));
    await tester.pumpAndSettle();
    expect(behindSheet.value, 1);
    await tester.tap(find.text('open second'));
    await tester.pumpAndSettle();
    expect(behindSheet.value, 1, reason: 'a second sheet keeps the page back');
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    expect(picked, 'second');
    expect(behindSheet.value, 1, reason: 'the first sheet is still open');
    await tester.tapAt(const Offset(10, 3));
    await tester.pumpAndSettle();
    expect(behindSheet.value, 0);
    expect(find.text('open second'), findsNothing);
  });

  testWidgets('closing a choices sheet picks nothing', (tester) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.tap(find.text('open first'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open second'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(CupertinoIcons.xmark).last);
    await tester.pumpAndSettle();
    expect(picked, isNull);
    expect(find.text('open second'), findsOneWidget);
  });

  testWidgets('with reduced motion sheets open and close at once', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(app(calm: true));
    await tester.tap(find.text('open first'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    final early = tester.getTopLeft(find.text('open second')).dy;
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('open second')).dy, early);
    expect(behindSheet.value, 1);
  });

  testWidgets('on a wide window a sheet is a box in the middle', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    final context = tester.element(find.byType(Navigator).first);
    showSheet<void>(context, const SizedBox.expand(key: Key('inside')));
    await tester.pumpAndSettle();
    final box = tester.getRect(find.byKey(const Key('inside')));
    expect(box.width, 520);
    expect(box.center.dx, 600);
    expect(box.top, greaterThan(0), reason: 'it does not touch the top');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('inside')), findsNothing);
  });
}
