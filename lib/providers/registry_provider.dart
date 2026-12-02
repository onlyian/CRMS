import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/registry.dart';
import 'auth_provider.dart';

final registryProvider = FutureProvider.autoDispose<Registry>((ref) async {
  final session = ref.watch(authProvider);
  return Registry(await session.registry());
});
