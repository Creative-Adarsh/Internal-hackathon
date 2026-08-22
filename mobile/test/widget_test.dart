import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/app.dart';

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
    expect(find.text('Family / Group'), findsOneWidget);
    expect(find.text('Lost & Found Department'), findsOneWidget);
  });
}
