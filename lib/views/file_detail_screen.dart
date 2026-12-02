import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/registry.dart';
import '../models/staff_user.dart';
import '../providers/auth_provider.dart';
import 'widgets/registry_widgets.dart';

class FileDetailScreen extends ConsumerWidget {
  const FileDetailScreen(this.id,{super.key});
  final int id;
  @override
  Widget build(BuildContext context,WidgetRef ref)=>RegistryPage('File details',(data){
    final f=data.file(id);
    if(f==null)return [const Text('File not found.')];
    final u=ref.read(authProvider).user!;
    final manager=u.role==StaffRole.manager;
    final p=data.pending(id);
    final requests=data.requests.where((r)=>r['file_id']==id);
    final actions=[
      if(p==null && manager && f['holder']==null && requests.any((r)=>r['status']=='Approved')) 'Issue',
      if(p==null && !manager && f['holder']==u.id)...['Transfer','Return'],
      if(p==null && !manager && f['holder']==null && !requests.any((r)=>['Approved','Submitted'].contains(r['status']))) 'Request',
      if(p!=null && p['recipient']==u.id)...['Confirm','Reject'],
      if(p!=null && p['sender']==u.id)'Cancel',
    ];
    return [Align(alignment: Alignment.centerLeft, child: TextButton.icon(
      icon: const Icon(Icons.arrow_back), label: const Text('File register'), onPressed: () => context.go('/files'))),
      Panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(reference(f),style:Theme.of(context).textTheme.headlineMedium),
      Text("${f['station']} · ${f['court']} · ${f['division']} · ${f['category']}"),
      const Divider(height:28),Text("Confirmed location: ${f['location']}"),
      Text("Custodian: ${data.person(f['holder'])}"),Text("Home shelf: ${f['shelf']}"),
      if(f['due']!=null)Text("Expected return: ${f['due']}"),
      if(p!=null)Text("Pending ${p['kind']} to ${data.person(p['recipient'])} at ${p['destination']}"),
      const SizedBox(height:16),Wrap(spacing:8,runSpacing:8,children:[
        for(final a in actions) FilledButton(onPressed:()=>context.go('/files/$id/action/$a${p==null?'':'?handover=${p['id']}'}'),child:Text(a)),
        if(manager)OutlinedButton(onPressed:()=>context.go('/files/$id/label'),child:const Text('Shelf label')),
      ])])),
      const ListTile(title:Text('Movement history')),
      Panel(Column(children:[
        for(final m in data.moves.where((m)=>m['file_id']==id))ListTile(
          title:Text("${m['kind']} · ${m['status']}"),subtitle:Text("${data.person(m['sender'])} → ${data.person(m['recipient'])}\n${m['destination']} · ${m['reason']}\nStarted ${m['created_at']}${m['status']=='Pending'?'':'\n${m['updated_at']} · ${m['resolution']}'}")),
        ListTile(title:const Text('File registered'),subtitle:Text("${data.person(f['registered_by'])} · ${f['created_at']}")),
      ])),
    ];
  });
}
