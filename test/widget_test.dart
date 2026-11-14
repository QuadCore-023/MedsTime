import 'package:flutter_test/flutter_test.dart';
import 'package:meds_time/main.dart';
import 'package:meds_time/services/meds_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('MedsTimeApp smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = MedsStorage();
    await storage.init();

    await tester.pumpWidget(MedsTimeApp(storage: storage));
    expect(find.text('MedsTime!'), findsOneWidget);
  });
}
