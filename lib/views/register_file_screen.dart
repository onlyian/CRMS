import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../providers/registry_provider.dart';
import 'widgets/registry_widgets.dart';

class RegisterFileScreen extends ConsumerStatefulWidget {
  const RegisterFileScreen({super.key});
  @override
  ConsumerState<RegisterFileScreen> createState()=>_RegisterFileState();
}
class _RegisterFileState extends ConsumerState<RegisterFileScreen>{
  final key=GlobalKey<FormState>();
  final values=<String,dynamic>{};
  @override
  Widget build(BuildContext context)=>RegistryPage('Register a file',(_)=>[Panel(Form(key:key,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('Case identity · Nyamira Law Courts'),
    for(final (name,label) in [('court','Court level'),('division','Division'),('category','Case category'),('number','Case number / index'),('year','Case year'),('shelf','Home shelf')])
      TextFormField(decoration:InputDecoration(labelText:label),initialValue:name=='year'?DateTime.now().year.toString():null,
        validator:(v){
          if(v==null||v.trim().isEmpty)return 'Enter the $label';
          if(name=='year' && ((int.tryParse(v)??0)<1900||(int.tryParse(v)??0)>2100))return 'Enter a year between 1900 and 2100';
          return null;
        },onSaved:(v)=>values[name]=name=='year'?int.parse(v!.trim()):v!.trim()),
    const SizedBox(height:18),SaveButton('Save file',()async{
      if(!key.currentState!.validate())return;
      key.currentState!.save();
      final row=await ref.read(authProvider).save('files',values);
      if(!mounted)return;
      ref.invalidate(registryProvider);context.go("/files/${row['id']}");
    }),
  ])))]);
}
