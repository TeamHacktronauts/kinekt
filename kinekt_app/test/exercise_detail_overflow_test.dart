import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinekt_app/core/theme/kinekt_theme.dart';
import 'package:kinekt_app/models/exercise_data.dart';
import 'package:kinekt_app/screens/exercise_detail_screen.dart';

void main() {
  testWidgets('ExerciseDetailScreen renders all 50 exercises without any RenderFlex overflow',
      (WidgetTester tester) async {
    final List<FlutterErrorDetails> errors = [];
    FlutterError.onError = (FlutterErrorDetails details) {
      errors.add(details);
      debugPrint('OVERFLOW_ERROR: ${details.exceptionAsString()}');
    };

    // Test on a narrow screen with 3-button system nav bar insets
    tester.view.physicalSize = const Size(340 * 2, 640 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    for (final ex in ExerciseCatalog.allExercises) {
      await tester.pumpWidget(
        MaterialApp(
          theme: KinektTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(340, 640),
              padding: EdgeInsets.only(bottom: 48), // 3-button navigation bar height
            ),
            child: ExerciseDetailScreen(exercise: ex),
          ),
        ),
      );
      await tester.pump();

      expect(errors, isEmpty,
          reason: 'RenderFlex overflow detected on ${ex.name} (${ex.id}) with target "${ex.defaultTarget}"');
    }
  });
}
