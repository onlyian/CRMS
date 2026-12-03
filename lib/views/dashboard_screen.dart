import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/staff_user.dart';
import '../models/registry.dart';
import '../providers/auth_provider.dart';
import 'widgets/registry_widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user!;
    final manager = user.role == StaffRole.manager;
    return RegistryPage(manager ? 'Registry overview' : 'My registry desk', (data) {
      final owned = data.files.where((f) => f['holder'] == user.id);
      final queue = data.moves.where((m) => m['status'] == 'Pending' &&
          (manager || m['recipient'] == user.id || m['sender'] == user.id));
      final cards = [
        (manager ? 'Registered files' : 'In my custody', manager ? data.files.length : owned.length, Icons.folder_outlined, pine, '/files'),
        (manager ? 'Outstanding' : 'Awaiting receipt', manager ? data.files.where((f)=>f['holder']!=null).length : queue.where((m)=>m['recipient']==user.id).length, Icons.outbox_outlined, const Color(0xff356b98), manager ? '/reports' : '/handovers'),
        ('Open requests', data.requests.where((r)=>r['status']=='Submitted').length, Icons.inbox_outlined, const Color(0xff77538d), '/requests'),
        (manager ? 'Pending handovers' : 'Outgoing', manager ? queue.length : queue.where((m)=>m['sender']==user.id).length, Icons.swap_horiz, const Color(0xff906619), '/handovers'),
      ];
      return [
        LayoutBuilder(builder:(context, box) {
          final columns = box.maxWidth >= 760 ? 4 : (box.maxWidth >= 290 ? 2 : 1);
          final width = (box.maxWidth - 12 * (columns - 1)) / columns;
          return Wrap(spacing:12,runSpacing:12,children:[
            for(final (label, count, icon, color, route) in cards)
              SizedBox(width:width,child:Material(color:Colors.white,clipBehavior:Clip.antiAlias,
                shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:const BorderSide(color:line)),
                child:InkWell(onTap:()=>context.go(route),child:Padding(padding:const EdgeInsets.all(16),
                  child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                    CircleAvatar(backgroundColor:color.withAlpha(22),foregroundColor:color,child:Icon(icon,size:20)),
                    const SizedBox(height:10),Text('$count',style:const TextStyle(fontSize:32,fontWeight:FontWeight.w700,color:pine)),
                    SizedBox(height:MediaQuery.textScalerOf(context).scale(38),child:Text(label,maxLines:2,style:const TextStyle(color:muted,fontSize:13))),
                  ]))))),
          ]);
        }),
        const SizedBox(height:22),
        Wrap(alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,spacing:12,runSpacing:8,children:[
          Text(manager?'Recent registrations':'Files in my custody',style:Theme.of(context).textTheme.titleLarge),
          Wrap(spacing:8,children:[TextButton(onPressed:()=>context.go('/files'),child:const Text('Open register')),
            if(manager)FilledButton.icon(onPressed:()=>context.go('/files/new'),icon:const Icon(Icons.add),label:const Text('New file'))]),
        ]),
        const SizedBox(height:10),fileRows((manager?data.files:owned).take(5),data),
        ListTile(contentPadding:EdgeInsets.zero,title:const Text('Handover queue'),trailing:TextButton(
          onPressed:()=>context.go('/handovers'),child:const Text('View all'))),
        Panel(Column(children:[if(queue.isEmpty)const Text('No pending handovers.'),
          for(final m in queue.take(4)) ListTile(contentPadding:EdgeInsets.zero,
            title:Text(reference(data.file(m['file_id'])!)),subtitle:Text(data.person(m['recipient'])),
            trailing:StatusPill(m['kind']),onTap:()=>context.go("/files/${m['file_id']}"))])),
      ];
    });
  }
}
