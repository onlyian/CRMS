import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/registry.dart';
import '../models/staff_user.dart';
import '../providers/auth_provider.dart';
import 'widgets/registry_widgets.dart';

class FileRegisterScreen extends ConsumerStatefulWidget {
  const FileRegisterScreen({super.key});
  @override
  ConsumerState<FileRegisterScreen> createState()=>_RegisterState();
}
class _RegisterState extends ConsumerState<FileRegisterScreen>{
  String query='',filter='All';
  @override
  Widget build(BuildContext context)=>RegistryPage('File register',(data)=>[
    Panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),labelText:'Search case reference or shelf'),onChanged:(v)=>setState(()=>query=v.trim().toLowerCase())),
      const SizedBox(height:12),Wrap(spacing:8,children:[for(final value in ['All','In storage','Issued','Pending handover'])
        ChoiceChip(label:Text(value),selected:filter==value,onSelected:(_)=>setState(()=>filter=value))]),
      if(ref.read(authProvider).user?.role==StaffRole.manager) TextButton.icon(onPressed:()=>context.go('/files/new'),icon:const Icon(Icons.add),label:const Text('Register file')),
    ])),
    fileRows(data.files.where((f)=>(filter=='All'||data.status(f)==filter)&&"${reference(f)} ${f['shelf']}".toLowerCase().contains(query)),data),
  ]);
}
