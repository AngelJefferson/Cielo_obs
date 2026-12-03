import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cielo_obs/app.dart';

void main() {
  testWidgets('CieloObsApp carga sin errores', (WidgetTester tester) async {
    await tester.pumpWidget(const CieloObsApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}