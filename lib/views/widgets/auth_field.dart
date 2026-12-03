import 'package:flutter/material.dart';

String? validateEmail(String? value) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '')
        ? null : 'Enter a valid email address';

class AuthField extends StatefulWidget {
  const AuthField(this.label, this.icon, {super.key, this.controller,
    this.secret = false, this.email = false, this.validator});
  final String label;
  final IconData icon;
  final TextEditingController? controller;
  final bool secret;
  final bool email;
  final FormFieldValidator<String>? validator;

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  bool hidden = true;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.label, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF39483F))),
      const SizedBox(height: 9),
      TextFormField(
        controller: widget.controller,
        obscureText: widget.secret && hidden,
        autocorrect: !widget.secret,
        enableSuggestions: !widget.secret,
        keyboardType: widget.email ? TextInputType.emailAddress : TextInputType.text,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          hintText: widget.email ? 'you@example.com' : widget.label,
          prefixIcon: Icon(widget.icon, size: 21),
          suffixIcon: widget.secret ? IconButton(
            tooltip: hidden ? 'Show password' : 'Hide password',
            onPressed: () => setState(() => hidden = !hidden),
            icon: Icon(hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined),
          ) : null,
        ),
        validator: widget.validator ?? (value) =>
            value == null || value.trim().isEmpty ? 'Enter your ${widget.label}' : null,
      ),
    ]),
  );
}
