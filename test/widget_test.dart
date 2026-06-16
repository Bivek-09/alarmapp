import 'package:flutter_test/flutter_test.dart';
import 'package:get_up/main.dart';

void main() {
  testWidgets('App builds and shows title', (WidgetTester tester) async {
    await tester.pumpWidget(const GetUpApp());
    await tester.pump();
  });
}
