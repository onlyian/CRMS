import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/auth_controller.dart';
import '../../models/registry.dart';
import '../../providers/registry_provider.dart';

const pine = Color(0xff173d30);
const brass = Color(0xffe2c779);
const sheet = Color(0xfff5f4ee);

class RegistryPage extends ConsumerWidget {
  const RegistryPage(this.title, this.builder, {super.key});
  final String title;
  final List<Widget> Function(Registry) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ListView(
    padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 680 ? 18 : 32),
    children: [
      Text(title, style: const TextStyle(fontFamily: 'Register Serif', fontSize: 36, color: pine)),
      const SizedBox(height: 18),
      ...ref.watch(registryProvider).when(
        data: builder,
        loading: () => [const LinearProgressIndicator()],
        error: (e, _) => [Text(apiMessage(e)), TextButton(onPressed: () => ref.invalidate(registryProvider), child: const Text('Retry'))],
      ),
    ],
  );
}

class Panel extends StatelessWidget {
  const Panel(this.child,{super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: Colors.white,borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xffdddfd4))), child: child);
}

class FileRow extends StatelessWidget {
  const FileRow(this.file,this.registry,{super.key});
  final Entry file;
  final Registry registry;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero, leading: const Icon(Icons.folder_outlined,color: pine),
    title: Text(reference(file)), subtitle: Text("${file['division']} · ${file['location']}\n${registry.status(file)}"),
    trailing: const Icon(Icons.chevron_right), onTap: () => context.go("/files/${file['id']}"));
}

Widget fileRows(Iterable<Entry> rows, Registry registry) {
  final files = rows.toList();
  return Panel(LayoutBuilder(builder: (context, size) {
    if (files.isEmpty) return const Text('No files match this view.');
    if (size.maxWidth < 680) {
      return Column(children: [for (final file in files) FileRow(file, registry)]);
    }
    Widget cell(Widget child, int flex) => Expanded(flex: flex, child: child);
    return Column(children: [
      DefaultTextStyle(
        style: const TextStyle(color: pine, fontSize: 12, fontWeight: FontWeight.w700),
        child: Row(children: [
          cell(const Text('Case reference'), 3), cell(const Text('Court / division'), 3),
          cell(const Text('Confirmed location'), 3), cell(const Text('Custody'), 2),
        ]),
      ),
      const Divider(),
      for (final file in files)
        InkWell(
          onTap: () => context.go("/files/${file['id']}"),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(children: [
              cell(Text(reference(file), style: const TextStyle(fontWeight: FontWeight.w700, color: pine)), 3),
              cell(Text("${file['court']}\n${file['division']}"), 3),
              cell(Text(file['location']), 3),
              cell(Text(registry.status(file)), 2),
            ]),
          ),
        ),
    ]);
  }));
}

class SaveButton extends ConsumerStatefulWidget {
  const SaveButton(this.label,this.action,{super.key});
  final String label;
  final Future<void> Function() action;
  @override
  ConsumerState<SaveButton> createState() => _SaveButtonState();
}
class _SaveButtonState extends ConsumerState<SaveButton> {
  bool busy = false;
  Future<void> run() async {
    if (busy) return;
    setState(() => busy = true);
    try { await widget.action(); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiMessage(e)))); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) => FilledButton(onPressed: busy ? null : run,child: Text(busy ? 'Working…' : widget.label));
}
