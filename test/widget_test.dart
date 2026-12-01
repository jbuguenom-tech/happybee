import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:happybee/widgets/common.dart';

void main() {
  testWidgets('el wordmark muestra HAPPY y Bee', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Center(child: HappyBeeWordmark()))),
    );
    expect(find.text('HAPPY'), findsOneWidget);
    expect(find.text('Bee'), findsOneWidget);
  });
}
