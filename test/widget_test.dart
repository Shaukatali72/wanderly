import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wanderly/features/planner/data/planner_repository.dart';
import 'package:wanderly/main.dart';

void main() {
  testWidgets('creates itinerary with requested destination', (tester) async {
    await tester.pumpWidget(WanderlyApp(repository: DemoPlannerRepository()));
    await tester.enterText(find.byKey(const Key('destination')), 'Jaipur');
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
    expect(find.text('Jaipur'), findsOneWidget);
    expect(find.text('Day 1'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Day 3'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Day 3'), findsOneWidget);
  });
}
