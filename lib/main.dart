import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/router_provider.dart';

void main() => runApp(const ProviderScope(child: RegisterApp()));

class RegisterApp extends ConsumerWidget {
  const RegisterApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Nyamira Law Courts RMS',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF183B2B)),
    ),
    routerConfig: ref.watch(routerProvider),
  );
}
