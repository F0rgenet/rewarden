import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'reward.freezed.dart';

enum RewardCategory {
  drinks('drinks'),
  entertainment('entertainment'),
  shopping('shopping'),
  other('other');

  const RewardCategory(this.dbName);

  final String dbName;

  static RewardCategory parse(String? value) =>
      RewardCategory.values.firstWhereOrNull((item) => item.dbName == value) ??
      RewardCategory.other;
}

@freezed
abstract class Reward with _$Reward {
  const Reward._();

  const factory Reward({
    required String id,
    required String title,
    String? description,
    RewardCategory? category,
    required int priceCoins,
    String? imagePath,
    String? generationStatus,
    // Временный подписанный URL из Storage; в БД не сохраняется.
    @JsonKey(includeFromJson: false, includeToJson: false) String? imageUrl,
  }) = _Reward;

  factory Reward.fromJson(Map<String, dynamic> json) {
    return Reward(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      category: RewardCategory.parse(json['category'] as String?),
      priceCoins: (json['price_coins'] as num).toInt(),
      imagePath: json['image_path'] as String?,
      generationStatus: json['generation_status'] as String?,
    );
  }

  RewardCategory get categoryOrDefault => category ?? RewardCategory.other;
}
