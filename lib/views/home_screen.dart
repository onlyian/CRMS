import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/auth_controller.dart';
import '../models/staff_user.dart';
import '../providers/auth_provider.dart';
import 'widgets/auth_layout.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool busy = false;
  String? error;
  String? station;
  List<StaffUser> pending = [];

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh({int? approveId}) async {
    if (busy) return;
    setState(() { busy = true; error = null; });
    final auth = ref.read(authProvider);
    try {
      if (approveId != null) await auth.approve(approveId);
      await auth.refreshProfile();
      final user = auth.user;
      final location = user?.approved == true ? await auth.station() : null;
      final officers = user?.role == StaffRole.manager
          ? await auth.pendingOfficers() : <StaffUser>[];
      if (mounted) setState(() { station = location; pending = officers; });
    } catch (e) {
      if (mounted) setState(() => error = apiMessage(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> logout() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await ref.read(authProvider).logout();
    } catch (e) {
      if (mounted && ref.read(authProvider).user != null) {
        await showStaffMessage(context, apiMessage(e));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    if (user == null) return const SizedBox.shrink();
    return Scaffold(
      appBar: AppBar(title: const Text('Staff home'), actions: [
        TextButton(onPressed: busy ? null : logout, child: const Text('Sign out')),
      ]),
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
        Text('Welcome, ${user.name}', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(user.role.label),
        const Divider(height: 32),
        if (!user.approved) const Text('Your staff account is awaiting Records Manager approval. Refresh after approval to open the register.'),
        if (user.approved && station != null) Text('$station · Closed Case File Register'),
        if (busy) const LinearProgressIndicator(),
        if (error != null) Text(error!),
        Align(alignment: Alignment.centerLeft, child: TextButton(
          onPressed: busy ? null : () => refresh(), child: const Text('Refresh'))),
        if (user.role == StaffRole.manager && user.approved) ...[
          const Text('Officer access requests'),
          if (!busy && error == null && pending.isEmpty) const Text('No pending requests.'),
          for (final officer in pending) ListTile(
            title: Text(officer.name), subtitle: Text(officer.email),
            trailing: TextButton(onPressed: busy ? null : () => refresh(approveId: officer.id),
              child: const Text('Approve')),
          ),
        ],
      ])),
    );
  }
}
