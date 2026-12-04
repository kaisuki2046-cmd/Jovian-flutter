import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/fortune/view/fortune_timeline.dart';

void main() {
  testWidgets('markers respond to wrapping at their own reading proportions', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 700);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const shortCopy = ValueKey('short-forecast');
    const longCopy = ValueKey('long-forecast');
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FortuneTimeline(
            accent: Color(0xffa75370),
            paper: Color(0xfff9dce2),
            items: [
              FortuneTimelineItem(
                icon: Icons.star_outline,
                title: Text('Today'),
                minimumMarkerHeight: 72,
                gapAfter: 15,
                child: Text('Take a walk.', key: shortCopy),
              ),
              FortuneTimelineItem(
                icon: Icons.directions_walk_outlined,
                title: Text('Outings'),
                child: Text(
                  'Meet a friend nearby and take the scenic route. Leave '
                  'extra time between appointments so a late arrival need '
                  'not affect the rest of the afternoon.',
                  key: longCopy,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final shortMarker = find.byKey(
      const ValueKey(('fortune-timeline-marker', 0)),
    );
    final longMarker = find.byKey(
      const ValueKey(('fortune-timeline-marker', 1)),
    );
    final wideHeight = tester.getSize(longMarker).height;
    final shortBounds = tester.getRect(shortMarker);
    expect(
      shortBounds.bottom,
      greaterThan(tester.getRect(find.byKey(shortCopy)).bottom),
    );
    expect(
      tester.getTopLeft(longMarker).dy - shortBounds.bottom,
      closeTo(15, 1),
    );

    tester.view.physicalSize = const Size(320, 700);
    await tester.pumpAndSettle();

    final marker = tester.getRect(longMarker);
    expect(marker.height, greaterThan(wideHeight));
    expect(
      marker.bottom,
      lessThan(tester.getRect(find.byKey(longCopy)).bottom),
    );
    expect(
      tester.getCenter(find.byIcon(Icons.directions_walk_outlined)),
      marker.center,
    );
  });
}
