import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile.freezed.dart';

@freezed
abstract class Profile with _$Profile {
  const Profile._();

  const factory Profile({
    required String id,
    required String displayName,
    required String timezone,
    @Default(true) bool notificationsEnabled,
  }) = _Profile;

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      displayName: json['display_name'] as String,
      timezone: json['timezone'] as String,
      notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
    );
  }
}
