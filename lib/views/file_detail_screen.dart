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
      StatusPill(data.status(f)),const SizedBox(height:12),
      Text(reference(f),style:Theme.of(context).textTheme.headlineSmall),
      Text("${f['court']} · ${f['division']} · ${f['category']}",style:const TextStyle(color:muted)),
      const Divider(height:28),
      Wrap(spacing:32,runSpacing:16,children:[
        Fact('Location',f['location']),Fact('Custodian',data.person(f['holder'])),
        Fact('Home shelf',f['shelf']),if(f['due']!=null)Fact('Due',f['due']),
      ]),
      if(p!=null)...[const Divider(height:28), Wrap(spacing:12,runSpacing:6,children:[
        StatusPill(p['kind']),Fact('Recipient',data.person(p['recipient'])),Fact('Destination',p['destination']),
      ])],
      const SizedBox(height:16),Wrap(spacing:8,runSpacing:8,children:[
        for(final a in actions) FilledButton(onPressed:(){
          final route=Uri(path:'/files/$id/action/$a',queryParameters:p==null?null:{'handover':p['id'].toString()});
          context.go(route.toString());
        },child:Text(a)),
        if(manager)OutlinedButton(onPressed:()=>context.go('/files/$id/label'),child:const Text('Shelf label')),
      ])])),
      const ListTile(title:Text('Movement history')),
      Panel(Column(children:[
        for(final m in data.moves.where((m)=>m['file_id']==id))
          ExpansionTile(tilePadding:EdgeInsets.zero,title:Wrap(spacing:8,runSpacing:4,children:[
            Text(m['kind']),StatusPill(m['status'])]),
            subtitle:Text("${data.person(m['sender'])} → ${data.person(m['recipient'])}"),
            children:[Align(alignment:Alignment.centerLeft,child:Padding(padding:const EdgeInsets.only(bottom:16),
              child:Wrap(spacing:22,runSpacing:12,children:[
                Fact('Destination',m['destination']),Fact('Purpose',m['reason']),
                Fact('Started',m['created_at']),if(m['resolution']!=null)Fact('Outcome',m['resolution']),
                if(m['status']!='Pending')Fact('Resolved',m['updated_at']),
              ])))]),
        ListTile(title:const Text('File registered'),subtitle:Text("${data.person(f['registered_by'])} · ${f['created_at']}")),
      ])),
    ];
  });
}
