import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/registry.dart';
import '../providers/auth_provider.dart';
import '../providers/registry_provider.dart';
import 'widgets/registry_widgets.dart';

class CustodyActionScreen extends ConsumerStatefulWidget {
  const CustodyActionScreen(this.id,this.action,this.moveId,{super.key});
  final int id;
  final String action;
  final int? moveId;
  @override
  ConsumerState<CustodyActionScreen> createState()=>_ActionState();
}
class _ActionState extends ConsumerState<CustodyActionScreen>{
  final form=GlobalKey<FormState>();
  final values=<String,dynamic>{};
  int? recipient;
  @override
  Widget build(BuildContext context){
    final action=widget.action;
    return RegistryPage(action,(data){
      final id=widget.id,f=data.file(id),p=data.pending(id);
      if(f==null)return [const Text('File not found.')];
      final move=['Issue','Transfer','Return'].contains(action);
      final resolve=['Confirm','Reject','Cancel'].contains(action);
      if(!move && !resolve && action!='Request')return [const Text('Unknown file action.')];
      if(resolve && (p==null || p['id']!=widget.moveId))return [const Text('This handover has already changed.')];
      final choices=data.people.where((u)=>u['id']!=ref.read(authProvider).user!.id &&
        u['role']==(action=='Return'?'records_manager':'registry_officer') &&
        (action!='Issue'||data.requests.any((r)=>r['file_id']==id&&r['officer']==u['id']&&r['status']=='Approved')));
      final fields=[
        if(move&&action!='Return')('destination','Destination desk'),
        if(action=='Issue')('due','Expected return (optional, YYYY-MM-DD)'),
        if(action=='Confirm'&&p?['kind']=='Return')('shelf','Confirmed storage shelf'),
        if(action!='Confirm')('reason','Purpose or reason'),
      ];
      return [Panel(Form(key:form,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Fact(f['location'],reference(f)),
        if(action=='Confirm')const Text('Confirm only after receiving the physical folder.'),
        const SizedBox(height:14),
        if(move)DropdownButtonFormField<int>(isExpanded:true,decoration:formStyle('Intended recipient'),
          items:[for(final u in choices) DropdownMenuItem(value:u['id'] as int,child:Text(u['name']))],
          validator:(v)=>v==null?'Select an eligible recipient':null,onChanged:(v)=>recipient=v),
        for(final (key,label) in fields)Padding(padding:const EdgeInsets.only(top:16),child:TextFormField(decoration:formStyle(label),
          validator:(s)=>key!='due'&&(s??'').trim().isEmpty?'Required':null,
          onSaved:(s){if((s??'').trim().isNotEmpty)values[key]=s!.trim();else values.remove(key);})),
        const SizedBox(height:16),Wrap(spacing:8,children:[SaveButton(action,()async{
          if(!form.currentState!.validate())return;
          form.currentState!.save();
          final path=resolve?'handovers/${widget.moveId}/resolve':'files/$id/${move?'handovers':'requests'}';
          await ref.read(authProvider).save(path,{...values,if(move)...{'kind':action,'recipient':recipient},
            if(resolve)'status':{'Confirm':'Confirmed','Reject':'Rejected','Cancel':'Cancelled'}[action]});
          if(!mounted)return;
          ref.invalidate(registryProvider);context.go('/files/$id');
        }),TextButton(onPressed:()=>context.go('/files/$id'),child:const Text('Back to file'))])
      ])))];
    });
  }
}
