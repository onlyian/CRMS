import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../controllers/auth_controller.dart';
import 'package:go_router/go_router.dart';

import 'widgets/auth_field.dart';
import 'widgets/auth_layout.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      await ref.read(authProvider).login(email.text, password.text);
    } catch (error) {
      if (mounted) await showStaffMessage(context, apiMessage(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AuthLayout(
    formKey: form,
    title: 'Welcome back',
    description: 'Sign in to your records management workspace.',
    fields: [
      AuthField('Email address', Icons.alternate_email, controller: email, email: true, validator: validateEmail),
      AuthField('Password', Icons.lock_outline, controller: password, secret: true,
        validator: (value) => value == null || value.isEmpty ? 'Enter your password' : null),
      Align(alignment: Alignment.centerRight,
        child: TextButton(onPressed: () => showStaffMessage(context,
          'Contact your records manager to reset your password.'),
          child: const Text('Forgot password?'))),
    ],
    buttonLabel: 'Sign in',
    buttonIcon: Icons.login,
    onSubmit: busy ? null : submit,
    prompt: 'New to the workspace?',
    linkLabel: 'Create an account',
    onSwitch: busy ? null : () => context.go('/signup'),
  );
}
