import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/rewards_repository.dart';
import '../../domain/reward.dart';

part 'rewards_controller.g.dart';

@riverpod
Future<List<Reward>> rewards(Ref ref) {
  return ref.watch(rewardsRepositoryProvider).fetchActive();
}
