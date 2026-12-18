import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_companion/feature/common/scroll_end_hint.dart';

void main() {
  testWidgets('end hint fades in at the end and out when scrolling up', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScrollEndHint(
            child: ListView.builder(
              itemCount: 60,
              itemExtent: 60,
              itemBuilder: (context, index) => Text('row $index'),
            ),
          ),
        ),
      ),
    );

    AnimatedOpacity hint() =>
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));

    // A long list starts with content below: the hint is hidden.
    expect(hint().opacity, 0);

    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(hint().opacity, 1);

    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(hint().opacity, 0);
  });

  testWidgets('edge fade shows while a row overflows and hides at its end', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 120,
              height: 48,
              child: ScrollEdgeFade(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var index = 0; index < 10; index++)
                        SizedBox(width: 40, height: 48, child: Text('$index')),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    AnimatedOpacity fade() => tester.widget<AnimatedOpacity>(
      find.byKey(const ValueKey('scroll-edge-fade')),
    );

    // More content to the right: the fade is visible, and it does not take
    // pointers (the row keeps every tap/drag).
    expect(fade().opacity, 1);
    final fadeFinder = find.byKey(const ValueKey('scroll-edge-fade'));
    expect(
      tester.element(fadeFinder).findAncestorWidgetOfExactType<IgnorePointer>(),
      isNotNull,
    );
    // Behavioural check: the overlay never takes pointers from the row.
    expect(fadeFinder.hitTestable(), findsNothing);
    // The band is one control gap (12), not the old 24: a 24 px band covered
    // over half of the trailing syllabus chip and read as a smear over it.
    expect(tester.getSize(fadeFinder).width, 12);

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(-5000, 0),
    );
    await tester.pumpAndSettle();
    expect(fade().opacity, 0);

    await tester.drag(find.byType(SingleChildScrollView), const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(fade().opacity, 1);
  });

  testWidgets('edge fade stays hidden when the row fits', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 200,
              height: 48,
              child: ScrollEdgeFade(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var index = 0; index < 2; index++)
                        SizedBox(width: 40, height: 48, child: Text('$index')),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fade = tester.widget<AnimatedOpacity>(
      find.byKey(const ValueKey('scroll-edge-fade')),
    );
    expect(fade.opacity, 0);
  });

  testWidgets('vertical edge fade marks the bottom while a column overflows', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 120,
              height: 48,
              child: ScrollEdgeFade(
                axis: Axis.vertical,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (var index = 0; index < 10; index++)
                        SizedBox(width: 120, height: 40, child: Text('$index')),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    AnimatedOpacity fade() => tester.widget<AnimatedOpacity>(
      find.byKey(const ValueKey('scroll-edge-fade')),
    );

    // More content below: the band is visible, sits at the bottom edge of the
    // viewport (not the right edge), and fades downward.
    expect(fade().opacity, 1);
    final band = tester.getRect(find.byKey(const ValueKey('scroll-edge-fade')));
    final viewport = tester.getRect(find.byType(SingleChildScrollView));
    expect(band.height, 12);
    expect(band.width, viewport.width);
    expect(band.bottom, viewport.bottom);
    final gradient =
        (tester
                        .widget<DecoratedBox>(
                          find.descendant(
                            of: find.byKey(const ValueKey('scroll-edge-fade')),
                            matching: find.byType(DecoratedBox),
                          ),
                        )
                        .decoration
                    as BoxDecoration)
                .gradient!
            as LinearGradient;
    expect(gradient.begin, Alignment.topCenter);
    expect(gradient.end, Alignment.bottomCenter);

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -5000),
    );
    await tester.pumpAndSettle();
    expect(fade().opacity, 0);

    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(fade().opacity, 1);
  });

  testWidgets('vertical edge fade stays hidden when the column fits', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 120,
              height: 200,
              child: ScrollEdgeFade(
                axis: Axis.vertical,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (var index = 0; index < 2; index++)
                        SizedBox(width: 120, height: 40, child: Text('$index')),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fade = tester.widget<AnimatedOpacity>(
      find.byKey(const ValueKey('scroll-edge-fade')),
    );
    expect(fade.opacity, 0);
  });
}
