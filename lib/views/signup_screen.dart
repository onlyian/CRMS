import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../controllers/auth_controller.dart';
import 'package:go_router/go_router.dart';

import 'widgets/auth_field.dart';
import 'widgets/auth_layout.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmation = TextEditingController();
  bool busy = false;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    confirmation.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      await ref.read(authProvider).signup(name.text, email.text, password.text, confirmation.text);
    } catch (error) {
      if (mounted) await showStaffMessage(context, apiMessage(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AuthLayout(
    formKey: form,
    title: 'Create your account',
    description: 'Get started with your court records workspace.',
    fields: [
      AuthField('Full name', Icons.person_outline, controller: name),
      AuthField('Email address', Icons.alternate_email, controller: email, email: true, validator: validateEmail),
      AuthField('Password', Icons.lock_outline, controller: password, secret: true,
        validator: (value) {
          if (value == null || value.isEmpty) return 'Enter your password';
          return value.length < 8 ? 'Use at least 8 characters' : null;
        }),
      AuthField('Confirm password', Icons.lock_outline, controller: confirmation, secret: true,
        validator: (value) => value == password.text && (value?.isNotEmpty ?? false)
            ? null : 'Passwords must match'),
    ],
    buttonLabel: 'Create account',
    buttonIcon: Icons.person_add_alt,
    onSubmit: busy ? null : submit,
    prompt: 'Already have an account?',
    linkLabel: 'Sign in',
    onSwitch: busy ? null : () => context.go('/login'),
  );
}
