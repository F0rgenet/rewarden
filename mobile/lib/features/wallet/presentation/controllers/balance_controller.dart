import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'balance_controller.g.dart';

@Riverpod(keepAlive: true)
int coinsBalance(Ref ref) => 2450;
