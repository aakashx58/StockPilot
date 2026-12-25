import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stockpilot/app.dart';
import 'package:stockpilot/core/di/injection.dart';

import 'helpers/fake_api_adapter.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await getIt.reset();
    await configureDependencies(httpAdapter: fakeDummyJson());
  });

  const screens = {
    'small phone': Size(320, 640),
    'phone': Size(390, 844),
    'narrow tall': Size(360, 780),
    'landscape phone': Size(844, 390),
    'small landscape': Size(640, 360),
    'tablet': Size(820, 1180),
    'desktop': Size(1440, 900),
  };

  for (final entry in screens.entries) {
    testWidgets('onboarding slides fit ${entry.key}', (tester) async {
      tester.view.physicalSize = entry.value;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const StockPilotApp());
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Skip'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'slide 0');

      for (var slide = 1; slide < 4; slide++) {
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'slide $slide');
      }
      expect(find.text('Get started'), findsOneWidget);
    });
  }
}
