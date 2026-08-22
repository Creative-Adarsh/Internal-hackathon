import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/app.dart';

Future<void> reachRoleSelection(WidgetTester tester) async {
  await tester.pumpWidget(const KumbhConnectApp());
  await tester.tap(find.text('Get started'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Continue'));
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('onboarding reaches role selection', (tester) async {
    await tester.pumpWidget(const KumbhConnectApp());

    expect(find.text('Kumbh Connect'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Choose your language'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Individual'), findsOneWidget);
    expect(find.text('Family'), findsOneWidget);
    expect(find.text('Department Official'), findsOneWidget);
  });

  testWidgets('family registration follows the three Figma steps', (
    tester,
  ) async {
    await reachRoleSelection(tester);

    await tester.tap(find.text('Family'));
    await tester.pumpAndSettle();
    expect(find.text('Family Login'), findsOneWidget);

    await tester.tap(find.text('Create Family Account'));
    await tester.pumpAndSettle();
    expect(find.text('Create Family Account'), findsOneWidget);
    expect(find.text('STEP 1 OF 3'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Family Information'), findsOneWidget);
    expect(find.text('STEP 2 OF 3'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Add Family Members'), findsOneWidget);
    expect(find.text('STEP 3 OF 3'), findsOneWidget);
  });

  testWidgets('department login opens Lost and Found dashboard', (
    tester,
  ) async {
    await reachRoleSelection(tester);

    await tester.tap(find.text('Department Official'));
    await tester.pumpAndSettle();
    expect(find.text('Official Login'), findsOneWidget);

    await tester.ensureVisible(find.text('Secure Log In'));
    await tester.tap(find.text('Secure Log In'));
    await tester.pumpAndSettle();
    expect(find.text('Lost & Found Dashboard'), findsOneWidget);
    expect(find.text('Priority cases'), findsOneWidget);
  });
}
