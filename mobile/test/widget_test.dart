import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rewarden/features/settings/presentation/settings_screen.dart';
import 'package:rewarden/features/shop/presentation/shop_screen.dart';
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

  testWidgets('settings profile card opens name edit sheet', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Павел'));
    await tester.pumpAndSettle();

    expect(find.text('Имя пользователя'), findsOneWidget);
    expect(find.text('Сохранить'), findsOneWidget);
  });

  testWidgets('shop shows empty state when no rewards match filter',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: ShopScreen())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Другое'));
    await tester.pumpAndSettle();

    expect(find.text('Пока у тебя нет\nнаград в магазине'), findsOneWidget);
    expect(find.text('Вернуться на главную'), findsOneWidget);
  });
}
