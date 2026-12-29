import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wanderly/features/planner/data/planner_repository.dart';
import 'package:wanderly/main.dart';

Future<void> _loadFont(String family, List<String> files) async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(
      File('$root/bin/cache/artifacts/material_fonts/$file')
          .readAsBytes()
          .then(ByteData.sublistView),
    );
  }
  await loader.load();
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('docs/screenshots/$name.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

void main() {
  final enabled = Platform.environment['CAPTURE_SCREENSHOTS'] == '1';
  testWidgets('Capture implemented screens', (tester) async {
    await tester.runAsync(() async {
      await _loadFont('Roboto', [
        'Roboto-Regular.ttf',
        'Roboto-Medium.ttf',
        'Roboto-Bold.ttf',
      ]);
      await _loadFont('MaterialIcons', ['MaterialIcons-Regular.otf']);
      await Directory('docs/screenshots').create(recursive: true);
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: WanderlyApp(repository: DemoPlannerRepository()),
      ),
    );
    await tester.pumpAndSettle();
    await _capture(tester, key, 'planner');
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
    await _capture(tester, key, 'itinerary');

    await tester.tap(find.text('Save trip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved trips'));
    await tester.pumpAndSettle();
    await _capture(tester, key, 'saved-trips');
  }, skip: !enabled);
}
