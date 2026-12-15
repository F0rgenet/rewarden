import 'package:material_ui/material_ui.dart';

enum RewardCategory {
  drinks(
    'Напитки',
    Icons.local_cafe_rounded,
    Color(0xFFFF9A4E),
    Color(0xFF8A4A22),
  ),
  fun(
    'Развлечения',
    Icons.headphones_rounded,
    Color(0xFFA96BF0),
    Color(0xFF4B356E),
  ),
  shopping(
    'Покупки',
    Icons.shopping_bag_rounded,
    Color(0xFF42C987),
    Color(0xFF275B43),
  ),
  other(
    'Другое',
    Icons.auto_awesome_rounded,
    Color(0xFFF05D66),
    Color(0xFF6E3033),
  );

  const RewardCategory(this.label, this.icon, this.accent, this.accentDeep);

  final String label;
  final IconData icon;
  final Color accent;
  final Color accentDeep;
}

class RewardFixture {
  const RewardFixture({
    required this.id,
    required this.title,
    required this.priceCoins,
    required this.category,
  });

  final String id;
  final String title;
  final int priceCoins;
  final RewardCategory category;
}

const shopRewards = [
  RewardFixture(
    id: 'red-bull',
    title: 'Red Bull',
    priceCoins: 300,
    category: RewardCategory.drinks,
  ),
  RewardFixture(
    id: 'coffee',
    title: 'Кофе',
    priceCoins: 200,
    category: RewardCategory.drinks,
  ),
  RewardFixture(
    id: 'headphones',
    title: 'Наушники',
    priceCoins: 800,
    category: RewardCategory.fun,
  ),
  RewardFixture(
    id: 'cinema',
    title: 'Кино',
    priceCoins: 400,
    category: RewardCategory.fun,
  ),
  RewardFixture(
    id: 'sneakers',
    title: 'Кроссовки',
    priceCoins: 1500,
    category: RewardCategory.shopping,
  ),
  RewardFixture(
    id: 'pizza',
    title: 'Пицца',
    priceCoins: 350,
    category: RewardCategory.shopping,
  ),
];
