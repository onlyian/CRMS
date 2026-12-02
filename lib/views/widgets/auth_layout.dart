import 'package:flutter/material.dart';
import 'brand_panel.dart';

Future<void> showStaffMessage(BuildContext context, String text) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Staff access'),
    content: Text(text),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Got it'))],
  ),
);

class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.title, required this.description,
    required this.fields, required this.buttonLabel, required this.buttonIcon,
    required this.onSubmit, required this.prompt, required this.linkLabel,
    required this.onSwitch, required this.formKey});

  final String title, description, buttonLabel, prompt, linkLabel;
  final List<Widget> fields;
  final IconData buttonIcon;
  final VoidCallback? onSubmit, onSwitch;
  final GlobalKey<FormState> formKey;

  @override
  Widget build(BuildContext context) {
    final panel = Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 500),
      child: Form(key: formKey, child: Column(
        mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('COURT RECORDS MANAGEMENT', style: TextStyle(fontSize: 11,
            letterSpacing: 2, color: Color(0xFF76752E), fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          Text(title, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Color(0xFF17271E))),
          const SizedBox(height: 10),
          Text(description, style: const TextStyle(color: Color(0xFF738078), height: 1.5)),
          const SizedBox(height: 32),
          ...fields,
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, height: 54, child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF686215),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: onSubmit, icon: Icon(buttonIcon),
            label: Text(buttonLabel, style: const TextStyle(fontSize: 16)),
          )),
          const SizedBox(height: 26),
          const Row(children: [Expanded(child: Divider()), Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Text('OR', style: TextStyle(color: Colors.grey, fontSize: 12))),
            Expanded(child: Divider())]),
          const SizedBox(height: 16),
          Center(child: Wrap(crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.center, children: [
              Text(prompt), TextButton(onPressed: onSwitch, child: Text(linkLabel)),
            ])),
          const SizedBox(height: 24),
          const Center(child: Text('Authorized court staff access',
            style: TextStyle(fontSize: 12, color: Color(0xFF77847C)))),
        ],
      )),
    ));
    return Scaffold(body: SafeArea(child: LayoutBuilder(builder: (context, size) {
      if (size.maxWidth >= 900) {
        return Row(children: [
          Expanded(child: SingleChildScrollView(child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: size.maxHeight), child: const BrandPanel()))),
          Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(48), child: panel)),
        ]);
      }
      return SingleChildScrollView(child: Column(children: [
        const BrandPanel(compact: true),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36), child: panel),
      ]));
    })));
  }
}
