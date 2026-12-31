import 'package:flutter_test/flutter_test.dart';
import 'package:spellora/app.dart';

void main() {
  testWidgets('Spellora renders home screen and navigation bar', (tester) async {
    await tester.pumpWidget(const SpelloraApp());
    await tester.pumpAndSettle();

    expect(find.text('Spellora'), findsOneWidget);
    expect(find.text('Start Practice'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Words'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
  });
}
