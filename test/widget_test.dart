import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bmi_calculator/calculator_brain.dart';
import 'package:bmi_calculator/components/reusable_card.dart';
import 'package:bmi_calculator/constants.dart';
import 'package:bmi_calculator/main.dart';
import 'package:bmi_calculator/screens/results_page.dart';

/// Kích thước màn hình điện thoại để test giống thực tế.
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

String valueOf(WidgetTester tester, String label) =>
    tester.widget<Text>(find.byKey(ValueKey('$label-value'))).data!;

void main() {
  group('CalculatorBrain', () {
    test('Công thức BMI = kg / m²', () {
      // 60 / 1.8² = 18.52 -> hiển thị 18.5, lớn hơn 18.5 nên là Normal.
      final c = CalculatorBrain(height: 180, weight: 60);
      expect(c.calculateBMI(), '18.5');
      expect(c.getResult(), 'Normal');
    });

    test('Phân loại Underweight / Normal / Overweight', () {
      expect(
        CalculatorBrain(height: 170, weight: 50).getResult(),
        'Underweight',
      );
      expect(CalculatorBrain(height: 170, weight: 65).getResult(), 'Normal');
      expect(
        CalculatorBrain(height: 170, weight: 80).getResult(),
        'Overweight',
      );
      expect(CalculatorBrain(height: 170, weight: 65).calculateBMI(), '22.5');
    });
  });

  testWidgets('Chọn giới tính đổi màu thẻ', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const BMICalculator());

    Color colourOf(String key) =>
        tester.widget<ReuseableCard>(find.byKey(ValueKey(key))).colour;

    expect(colourOf('male'), kInactiveCardColour);
    expect(colourOf('female'), kInactiveCardColour);

    await tester.tap(find.text('MALE'));
    await tester.pump();
    expect(colourOf('male'), kActiveCardColour);
    expect(colourOf('female'), kInactiveCardColour);

    await tester.tap(find.text('FEMALE'));
    await tester.pump();
    expect(colourOf('male'), kInactiveCardColour);
    expect(colourOf('female'), kActiveCardColour);
  });

  testWidgets('Nút + / – đổi cân nặng và tuổi, Slider đổi chiều cao', (
    tester,
  ) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const BMICalculator());

    await tester.tap(find.byKey(const ValueKey('WEIGHT-plus')));
    await tester.tap(find.byKey(const ValueKey('WEIGHT-plus')));
    await tester.pump();
    expect(valueOf(tester, 'WEIGHT'), '62');

    await tester.tap(find.byKey(const ValueKey('AGE-minus')));
    await tester.pump();
    expect(valueOf(tester, 'AGE'), '19');

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.min, 120);
    expect(slider.max, 220);
    expect(find.text('180'), findsOneWidget);
    await tester.drag(find.byType(Slider), const Offset(-1000, 0));
    await tester.pump();
    expect(find.text('120'), findsOneWidget);
  });

  testWidgets('CALCULATE sang ResultsPage, RE-CALCULATE quay lại', (
    tester,
  ) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const BMICalculator());

    // 180 cm, 60 kg -> tăng lên 70 kg: BMI 21.6, Normal
    for (var i = 0; i < 10; i++) {
      await tester.tap(find.byKey(const ValueKey('WEIGHT-plus')));
    }
    await tester.pump();

    await tester.tap(find.text('CALCULATE'));
    await tester.pumpAndSettle();
    expect(find.byType(ResultsPage), findsOneWidget);
    expect(find.text('21.6'), findsOneWidget);
    expect(find.text('NORMAL'), findsOneWidget);
    expect(
      find.text('You have a normal body weight. Good job!'),
      findsOneWidget,
    );

    await tester.tap(find.text('RE-CALCULATE'));
    await tester.pumpAndSettle();
    expect(find.byType(ResultsPage), findsNothing);
    expect(valueOf(tester, 'WEIGHT'), '70');
  });
}
