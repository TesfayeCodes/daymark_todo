import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:daymark_todo/main.dart';
import 'package:daymark_todo/providers/todo_provider.dart';

void main() {
  testWidgets('Daymark app loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TodoProvider(),
        child: const DaymarkApp(),
      ),
    );

    expect(find.text('Daymark'), findsOneWidget);
  });
}
