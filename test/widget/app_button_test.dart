import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daily_task_manager/shared/widgets/app_button.dart';

void main() {
  Widget buildButton({
    required String label,
    VoidCallback? onPressed,
    AppButtonVariant variant = AppButtonVariant.primary,
    bool isLoading = false,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: AppButton(
          label: label,
          onPressed: onPressed,
          variant: variant,
          isLoading: isLoading,
        ),
      ),
    );
  }

  group('AppButton', () {
    testWidgets('renders label text', (tester) async {
      await tester.pumpWidget(buildButton(label: 'Save'));
      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      bool pressed = false;
      await tester.pumpWidget(
          buildButton(label: 'Save', onPressed: () => pressed = true));
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(pressed, isTrue);
    });

    testWidgets('shows loading indicator when isLoading=true', (tester) async {
      await tester.pumpWidget(
          buildButton(label: 'Save', isLoading: true));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Save'), findsNothing);
    });

    testWidgets('outline variant renders OutlinedButton', (tester) async {
      await tester.pumpWidget(buildButton(
        label: 'Cancel',
        variant: AppButtonVariant.outline,
      ));
      expect(find.byType(OutlinedButton), findsOneWidget);
    });

    testWidgets('text variant renders TextButton', (tester) async {
      await tester.pumpWidget(buildButton(
        label: 'Skip',
        variant: AppButtonVariant.text,
      ));
      expect(find.byType(TextButton), findsOneWidget);
    });
  });
}
