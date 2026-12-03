import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/auth_controller.dart';
import '../../models/registry.dart';
import '../../providers/registry_provider.dart';

const pine = Color(0xff173d30);
const brass = Color(0xffe2c779);
const sheet = Color(0xfff7f9f8);

class RegistryPage extends ConsumerWidget {
  const RegistryPage(this.title, this.builder, {super.key});
  final String title;
  final List<Widget> Function(Registry) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ListView(
    padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 680 ? 18 : 32),
    children: [
      Text(title, style: const TextStyle(fontFamily: 'Register Serif', fontSize: 32, color: pine)),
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
      border: Border.all(color: const Color(0xffdfe7e2))), child: child);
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

const line = Color(0xffdce6df);
const muted = Color(0xff586c62);

class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = switch (label) {
      'In storage' || 'Confirmed' || 'Approved' || 'Active' => const Color(0xff176648),
      'Issued' || 'Issue' || 'Submitted' => const Color(0xff245e95),
      'Pending' || 'Pending handover' || 'Awaiting approval' => const Color(0xff805617),
      'Transfer' => const Color(0xff70459b),
      'Return' => const Color(0xff126878),
      'Declined' || 'Rejected' => const Color(0xffaa4144),
      _ => muted,
    };
    return Align(alignment: Alignment.centerLeft, widthFactor: 1, child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: Color.alphaBlend(color.withAlpha(18), Colors.white),
        border: Border.all(color: color.withAlpha(62)), borderRadius: BorderRadius.circular(20)),
      child: Text.rich(TextSpan(children: [
        WidgetSpan(alignment: PlaceholderAlignment.middle,child: Icon(Icons.circle,size:7,color:color)),
        TextSpan(text: '  $label'),
      ]), style: TextStyle(color:color,fontSize:12,fontWeight:FontWeight.w600)),
    ));
  }
}

InputDecoration searchStyle(String hint) => InputDecoration(
  hintText: hint, prefixIcon: const Icon(Icons.search_rounded, size: 20),
  filled: true, fillColor: Colors.white, isDense: true,
  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: line)),
  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: pine,width:1.5)),
  contentPadding: const EdgeInsets.symmetric(horizontal:18,vertical:14),
);

class Fact extends StatelessWidget {
  const Fact(this.label, this.value,{super.key});
  final String label, value;
  @override
  Widget build(BuildContext context) => Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(label,style:const TextStyle(color:muted,fontSize:12)),
    const SizedBox(height:4), Text(value,style:const TextStyle(color:pine,fontWeight:FontWeight.w600)),
  ]);
}

Widget fileRows(Iterable<Entry> rows, Registry data) {
  final files = rows.toList();
  Widget cell(Widget child, int flex) => Expanded(flex:flex,child:Padding(
    padding:const EdgeInsets.only(right:10),child:child));
  return Container(
    clipBehavior: Clip.antiAlias, margin:const EdgeInsets.only(bottom:16),
    decoration:BoxDecoration(color:Colors.white,border:Border.all(color:line),borderRadius:BorderRadius.circular(18)),
    child:LayoutBuilder(builder:(context,box){
      if(files.isEmpty)return const Padding(padding:EdgeInsets.all(24),child:Text('No matching files.'));
      final wide = box.maxWidth>=680;
      return Column(children:[
        if(wide)Container(color:const Color(0xffeef4f0),padding:const EdgeInsets.symmetric(horizontal:18,vertical:12),
          child:DefaultTextStyle(style:const TextStyle(color:muted,fontWeight:FontWeight.w600,fontSize:12),
            child:Row(children:[cell(const Text('Case reference'),4),cell(const Text('Location'),2),
              cell(const Text('Custody'),2),const SizedBox(width:24)]))),
        for(final f in files) ...[
          Material(color:Colors.white,child:InkWell(onTap:()=>context.go("/files/${f['id']}"),
            child:Padding(padding:const EdgeInsets.symmetric(horizontal:18,vertical:15),
              child:wide ? Row(children:[
                cell(Fact("${f['court']} · ${f['division']}",reference(f)),4),
                cell(Text(f['location']),2),cell(StatusPill(data.status(f)),2),
                const Icon(Icons.chevron_right,size:20,color:muted),
              ]) : Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Fact(f['location'],reference(f)),const SizedBox(height:8),StatusPill(data.status(f)),
              ])))),
          if(f!=files.last)const Divider(height:1,color:line),
        ],
      ]);
    }),
  );
}

InputDecoration formStyle(String label) => InputDecoration(
  labelText:label, filled:true, fillColor:Colors.white,
  contentPadding:const EdgeInsets.symmetric(horizontal:16,vertical:14),
  border:OutlineInputBorder(borderRadius:BorderRadius.circular(12)),
  enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:const BorderSide(color:line)),
);
