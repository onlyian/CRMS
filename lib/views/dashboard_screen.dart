import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/staff_user.dart';
import '../providers/auth_provider.dart';
import 'widgets/registry_widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context,WidgetRef ref){
    final user=ref.watch(authProvider).user!;
    final manager=user.role==StaffRole.manager;
    return RegistryPage(manager?'Registry overview':'My registry desk',(data){
      final owned=data.files.where((f)=>f['holder']==user.id);
      final queue=data.moves.where((m)=>m['status']=='Pending' && (manager||m['recipient']==user.id||m['sender']==user.id));
      final metrics=[
        (manager?'Registered files':'In my custody',manager?data.files.length:owned.length,'/files'),
        (manager?'Outstanding':'Awaiting my receipt',manager?data.files.where((f)=>f['holder']!=null).length:queue.where((m)=>m['recipient']==user.id).length,manager?'/reports':'/handovers'),
        ('Open requests',data.requests.where((r)=>r['status']=='Submitted').length,'/requests'),
        (manager?'Pending handovers':'My outgoing',manager?queue.length:queue.where((m)=>m['sender']==user.id).length,'/handovers')];
      return [
        Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),
          gradient:const LinearGradient(colors:[pine,Color(0xff35644c)])),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Icon(Icons.folder_copy_outlined,color:brass,size:32),const SizedBox(height:12),
            const Text('Closed case file register',style:TextStyle(color:Colors.white,fontFamily:'Register Serif',fontSize:28)),
            const SizedBox(height:16),
            FilledButton.tonalIcon(icon:Icon(manager?Icons.add:Icons.search),label:Text(manager?'Register file':'Find a file'),onPressed:()=>context.go(manager?'/files/new':'/files'))])),
        const SizedBox(height:18),
        Wrap(spacing:12,runSpacing:8,children:[for(final (label,count,route) in metrics)
          SizedBox(width:178,child:Panel(InkWell(onTap:()=>context.go(route),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('$count',style:const TextStyle(fontSize:32,color:pine,fontFamily:'Register Serif')),Text(label)]))))]),
        ListTile(contentPadding:EdgeInsets.zero,title:Text(manager?'Recent registrations':'Files in my custody'),trailing:TextButton(onPressed:()=>context.go('/files'),child:const Text('Open register'))),
        fileRows((manager?data.files:owned).take(5),data),
        ListTile(contentPadding:EdgeInsets.zero,title:const Text('Pending handovers'),onTap:()=>context.go('/handovers')),
        Panel(Column(children:[if(queue.isEmpty)const Text('No handovers awaiting action.'),
          for(final m in queue.take(4)) ListTile(title:Text("${m['kind']} to ${data.person(m['recipient'])}"),onTap:()=>context.go("/files/${m['file_id']}"))])),
      ];
    });
  }
}
