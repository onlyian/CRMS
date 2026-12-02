import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import 'widgets/registry_widgets.dart';

class PendingScreen extends ConsumerWidget {
  const PendingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Staff access')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Panel(Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.badge_outlined, size: 40, color: pine),
            const SizedBox(height: 16),
            Text('Awaiting approval', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text('Your Records Manager will review your account. Refresh here after approval to enter the workspace.'),
            const SizedBox(height: 16),
            Wrap(spacing: 8, children: [
              SaveButton('Refresh', session.refreshProfile),
              SaveButton('Sign out', session.logout),
            ]),
          ])),
        ),
      ),
    );
  }
}
