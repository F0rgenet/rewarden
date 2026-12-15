import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/profile_repository.dart';
import '../../domain/profile.dart';

part 'profile_controller.g.dart';

@riverpod
Future<Profile> profile(Ref ref) {
  return ref.watch(profileRepositoryProvider).fetch();
}

@riverpod
Future<int> coinsPerRuble(Ref ref) {
  return ref.watch(profileRepositoryProvider).fetchCoinsPerRuble();
}
