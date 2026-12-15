import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:collegio_mobile/main.dart';

void _setTestViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('welcome screen opens account creation form',
      (WidgetTester tester) async {
    _setTestViewport(tester);
    await tester.pumpWidget(const CollegioApp());

    expect(find.text('Everything your campus needs, in one place.'),
        findsOneWidget);
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    expect(find.text('Join your campus'), findsOneWidget);
    expect(find.byKey(const Key('auth-name')), findsOneWidget);
    expect(find.byKey(const Key('auth-email')), findsOneWidget);
    expect(find.byKey(const Key('auth-confirm-password')), findsOneWidget);
  });

  testWidgets('account creation validates required fields',
      (WidgetTester tester) async {
    _setTestViewport(tester);
    await tester.pumpWidget(const CollegioApp());
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Enter your email address'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(find.text('Confirm your password'), findsOneWidget);
  });

  testWidgets('sign in form opens from the welcome screen',
      (WidgetTester tester) async {
    _setTestViewport(tester);
    await tester.pumpWidget(const CollegioApp());
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byKey(const Key('auth-email')), findsOneWidget);
    expect(find.byKey(const Key('auth-password')), findsOneWidget);
  });
}
