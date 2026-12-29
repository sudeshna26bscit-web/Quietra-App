import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quietra/main.dart';
import 'package:quietra/models/noise_log.dart';
import 'package:quietra/services/auth_service.dart';
import 'package:quietra/state/noise_log_store.dart';

void main() {
  testWidgets('Quietra splash transitions to welcome screen and dashboard', (tester) async {
    final store = NoiseLogStore();
    await tester.pumpWidget(QuietraApp(store: store));

    // Verify splash screen content
    expect(find.text('Quietra'), findsOneWidget);
    expect(find.text('Manage neighbourhood noise log fairly'), findsOneWidget);
    expect(find.text('Preparing a calm, fair log...'), findsOneWidget);

    // Advance past splash duration & fade transition
    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pump(const Duration(milliseconds: 600));

    // Step 1: Submit
    expect(find.text('Submit objective noise reports'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 2: View
    expect(find.text('View patterns with clarity'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 3: Organize
    expect(find.text('Organize & share fairly'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // Login screen -> switch to Register -> sign in
    expect(find.text('Welcome back'), findsOneWidget);
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    // Registration screen
    expect(find.text('Create your account'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'e.g. Maya Patel'), 'Maya Patel');
    await tester.enterText(find.widgetWithText(TextFormField, 'name@example.com'), 'maya@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, '+1 (555) 234-5678'), '5552345678');
    await tester.enterText(find.widgetWithText(TextFormField, 'Create a strong password'), 'Quiet@2026');
    await tester.enterText(find.widgetWithText(TextFormField, 'Re-enter your password'), 'Quiet@2026');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    await tester.tap(find.text('Create Secure Account'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Total Noise Reports'), findsOneWidget);
    expect(find.text('Pending Reports'), findsOneWidget);
    expect(find.text('Resolved Reports'), findsOneWidget);
    expect(find.text('Recent Activity'), findsOneWidget);
  });

  test('NoiseLogStore adds, updates, and deletes logs fairly', () {
    final store = NoiseLogStore(seedData: false);
    expect(store.totalLogs, 0);

    store.addLog(
      category: NoiseCategory.music,
      intensity: 7,
      durationMinutes: 30,
      timestamp: DateTime(2026, 12, 29, 23, 15),
      location: 'Near Pine Ave',
      context: FairnessContext.oneOff,
      notes: 'Bass audible indoors.',
    );

    expect(store.totalLogs, 1);
    final entry = store.logs.first;
    expect(entry.isQuietHours, isTrue);
    expect(entry.status, LogStatus.logged);

    store.updateStatus(
      entry.id,
      LogStatus.resolved,
      resolutionNote: 'Friendly check-in resolved the volume.',
    );
    expect(store.resolvedCount, 1);

    final report = store.buildFairSummaryReport();
    expect(report, contains('Quietra'));
    expect(report, contains('Near Pine Ave'));

    store.deleteLog(entry.id);
    expect(store.totalLogs, 0);
  });

  test('SecureAuthService authenticates and locks after repeated failures', () {
    final auth = SecureAuthService();

    final ok = auth.signIn(
      email: 'resident@quietra.app',
      password: 'Quiet@2026',
    );
    expect(ok.success, isTrue);

    AuthResult? last;
    for (var i = 0; i < SecureAuthService.maxFailedAttempts; i++) {
      last = auth.signIn(
        email: 'resident@quietra.app',
        password: 'WrongPassword!',
      );
    }
    expect(last?.success, isFalse);
    expect(last?.errorType, AuthErrorType.accountLocked);
  });
}
