import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/registry_provider.dart';
import '../controllers/auth_controller.dart';
import 'widgets/registry_widgets.dart';

final _pending=FutureProvider.autoDispose((ref)=>ref.watch(authProvider).pendingOfficers());
class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});
  @override
  Widget build(BuildContext context,WidgetRef ref){
    final pending=ref.watch(_pending);
    return RegistryPage('Staff access',(data)=>[
    const ListTile(title:Text('Awaiting approval')),
    pending.when(loading:()=>const LinearProgressIndicator(),error:(e,_)=>TextButton(onPressed:()=>ref.invalidate(_pending),child:Text('${apiMessage(e)} · Retry')),
      data:(users)=>Panel(Column(children:[if(users.isEmpty)const Text('No pending applications.'),
        for(final u in users)ListTile(title:Text(u.name),subtitle:Text(u.email),trailing:SaveButton('Approve',()async{
          await ref.read(authProvider).approve(u.id);
          if(context.mounted){ref.invalidate(_pending);ref.invalidate(registryProvider);}
        }))]))),
    const ListTile(title:Text('Active staff')),
    Panel(Column(children:[for(final p in data.people)ListTile(title:Text(p['name']),trailing:const StatusPill('Active'),subtitle:Text(p['role']=='records_manager'?'Records Manager':'Registry Officer'))])),
  ]);
  }
}
