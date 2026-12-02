import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/registry.dart';
import '../models/staff_user.dart';
import '../providers/auth_provider.dart';
import '../providers/registry_provider.dart';
import 'widgets/registry_widgets.dart';

class RequestsScreen extends ConsumerWidget {
  const RequestsScreen({super.key});
  @override
  Widget build(BuildContext context,WidgetRef ref)=>RegistryPage('File requests',(data)=>[
    if(data.requests.isEmpty)const Panel(Text('No file requests. Open a stored file to request it.')),
    for(final r in data.requests)Panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      TextButton(onPressed:()=>context.go("/files/${r['file_id']}"),child:Text(reference(data.file(r['file_id'])!))),
      Text("${data.person(r['officer'])} · ${r['status']}"),Text(r['reason']),
      if(r['decision_reason']!=null)Text("Decision: ${r['decision_reason']}"),
      if(r['status']=='Submitted'&&ref.read(authProvider).user?.role==StaffRole.manager)
        Wrap(spacing:8,children:[for(final decision in ['Approved','Declined'])
          SaveButton(decision=='Approved'?'Approve':'Decline',()async{
            String? reason;
            if(decision=='Declined'){
              String input='';
              reason=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Decline request'),
                content:TextField(decoration:const InputDecoration(labelText:'Reason'),onChanged:(s)=>input=s.trim()),
                actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Back')),
                  FilledButton(onPressed:(){if(input.isNotEmpty)Navigator.pop(ctx,input);},child:const Text('Decline'))]));
              if(reason==null || !context.mounted)return;
            }
            await ref.read(authProvider).save("requests/${r['id']}/decision",{'status':decision,'reason':reason});
            if(context.mounted)ref.invalidate(registryProvider);
          })]),
    ]))]);
}
