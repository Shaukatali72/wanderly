import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wanderly/features/planner/data/planner_repository.dart';
import 'package:wanderly/main.dart';

void main() {
  testWidgets('save and reopen itinerary', (tester) async {
    await tester.pumpWidget(WanderlyApp(repository: DemoPlannerRepository()));
    await tester.enterText(find.byKey(const Key('destination')), 'Goa');
    await tester.scrollUntilVisible(
      find.text('Build itinerary'),
      250,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Build itinerary'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save trip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved trips'));
    await tester.pumpAndSettle();
    expect(find.text('Goa'), findsOneWidget);
    await tester.tap(find.text('Goa'));
    await tester.pumpAndSettle();
    expect(find.text('Day 1'), findsOneWidget);
  });
}
