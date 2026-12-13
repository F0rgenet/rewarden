import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rewarden/main.dart';

void main() {
  testWidgets('home screen renders greeting and navigation', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RewardenApp()));
    await tester.pumpAndSettle();

    expect(find.text('Привет,\nПавел!'), findsOneWidget);
    expect(find.text('Главная'), findsOneWidget);
    expect(find.text('Магазин'), findsOneWidget);
    expect(find.text('Кошелёк'), findsOneWidget);
    expect(find.text('Статистика'), findsOneWidget);
  });
}
