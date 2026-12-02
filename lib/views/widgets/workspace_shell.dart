import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/staff_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/registry_provider.dart';
import 'registry_widgets.dart';

class WorkspaceShell extends ConsumerWidget {
  const WorkspaceShell(this.child,this.path,{super.key});
  final Widget child;
  final String path;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final user = auth.user;
    if (user == null) return const SizedBox.shrink();
    final wide = MediaQuery.sizeOf(context).width >= 930;
    final links = [
      ('/home','Dashboard',Icons.dashboard_outlined),('/files','File register',Icons.folder_open),
      ('/requests','Requests',Icons.inbox_outlined),('/handovers','Handovers',Icons.swap_horiz),
      ('/lookup','Label lookup',Icons.qr_code),
      if (user.role == StaffRole.manager) ...[
        ('/reports','Reports',Icons.assessment_outlined),('/staff','Staff access',Icons.badge_outlined)],
    ];
    final menu = Material(color: pine,child: SafeArea(child: ListView(
      padding: const EdgeInsets.symmetric(horizontal:14,vertical:28),children:[
        const Icon(Icons.account_balance_outlined,color:brass,size:38),
        const SizedBox(height:12),
        const Center(child:Text('Court Register',style:TextStyle(fontFamily:'Register Serif',color:Colors.white,fontSize:26))),
        const SizedBox(height:30),
        for(final (route,label,icon) in links) ListTile(
          selected:path == route || path.startsWith('$route/'),
          selectedColor:brass,selectedTileColor:Colors.white12,textColor:Colors.white,iconColor:Colors.white70,
          shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12)),leading:Icon(icon),title:Text(label),
          onTap:(){if (!wide) Navigator.pop(context); context.go(route);}),
        const Divider(color:Colors.white24),
        Padding(padding:const EdgeInsets.all(12), child:Text('${user.name}\n${user.role.label}',style:const TextStyle(color:Colors.white70))),
        SaveButton('Sign out', auth.logout),
      ])));
    return Scaffold(backgroundColor:sheet, drawer:wide?null:Drawer(child:menu),
      appBar:AppBar(title:const Text('Nyamira Law Courts'),actions:[
        IconButton(tooltip:'Find a file',icon:const Icon(Icons.search),onPressed:()=>context.go('/files')),
        IconButton(tooltip:'Refresh workspace',icon:const Icon(Icons.refresh),onPressed:()=>ref.invalidate(registryProvider)),
      ]),
      body:Row(children:[if(wide) SizedBox(width:226,child:menu),Expanded(child: TweenAnimationBuilder<double>(
          key: ValueKey(path),
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
          tween: Tween(begin: 0.0, end: 1.0),
          builder: (_, value, page) => Opacity(opacity: value, child: page),
          child: child,
        ))]));
  }
}
