import 'package:flutter_test/flutter_test.dart';
import 'package:phasis_app/data/services/phasis_store.dart';
import 'package:phasis_app/main.dart';

void main() {
  testWidgets('Phasis launches on Welcome onboarding screen', (tester) async {
    await tester.pumpWidget(PhasisApp(store: PhasisStore()));
    expect(find.text('Phasis'), findsOneWidget);
  });
}
