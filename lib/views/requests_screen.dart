import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/registry.dart';
import '../models/staff_user.dart';
import '../providers/auth_provider.dart';
import '../providers/registry_provider.dart';
import 'widgets/registry_widgets.dart';

class RequestsScreen extends ConsumerStatefulWidget {
  const RequestsScreen({super.key});
  @override
  ConsumerState<RequestsScreen> createState()=>_RequestsState();
}

class _RequestsState extends ConsumerState<RequestsScreen>{
  String status='All';
  @override
  Widget build(BuildContext context)=>RegistryPage('File requests',(data){
    final rows=data.requests.where((r)=>status=='All'||r['status']==status);
    return [
    Wrap(spacing:8,runSpacing:6,children:[
      for(final option in ['All','Submitted','Approved','Issued','Declined'])
        ChoiceChip(label:Text(option),selected:status==option,shape:const StadiumBorder(),
          onSelected:(_)=>setState(()=>status=option)),
    ]),
    const SizedBox(height:12),
    if(rows.isEmpty)const Panel(Text('No matching requests.')),
    for(final r in rows)Panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      TextButton(onPressed:()=>context.go("/files/${r['file_id']}"),child:Text(reference(data.file(r['file_id'])!))),
      Wrap(spacing:12,runSpacing:6,crossAxisAlignment:WrapCrossAlignment.center,children:[
        StatusPill(r['status']),Text(data.person(r['officer']),style:const TextStyle(color:muted))]),
      const SizedBox(height:8),Text(r['reason']),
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
    ]))];});
}
