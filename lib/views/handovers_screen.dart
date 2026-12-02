import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/registry.dart';
import '../models/staff_user.dart';
import '../providers/auth_provider.dart';
import 'widgets/registry_widgets.dart';

class HandoversScreen extends ConsumerWidget {
  const HandoversScreen({super.key});
  @override
  Widget build(BuildContext context,WidgetRef ref)=>RegistryPage('Handovers',(data){
    final u=ref.read(authProvider).user!;
    final moves=data.moves.where((m)=>m['status']=='Pending'&&(u.role==StaffRole.manager||m['sender']==u.id||m['recipient']==u.id));
    return [if(moves.isEmpty)const Panel(Text('No handovers awaiting action.')),
      for(final m in moves)Panel(ListTile(title:Text("${reference(data.file(m['file_id'])!)} · ${m['kind']}"),
        subtitle:Text("${data.person(m['sender'])} → ${data.person(m['recipient'])}\n${m['destination']}"),
        trailing:const Icon(Icons.chevron_right),onTap:()=>context.go("/files/${m['file_id']}")))];});
}
