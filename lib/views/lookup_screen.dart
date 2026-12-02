import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'widgets/registry_widgets.dart';
class LookupScreen extends StatefulWidget {
  const LookupScreen({super.key});
  @override
  State<LookupScreen> createState()=>_LookupState();
}
class _LookupState extends State<LookupScreen>{
  String code='';
  String? error;
  @override
  Widget build(BuildContext context)=>RegistryPage('Label lookup',(data){
    void find(){final file=data.files.where((f)=>f['label']==code.trim().toLowerCase()).firstOrNull;
      if(file!=null){context.go("/files/${file['id']}");}else{setState(()=>error='Unknown identifier. Check the label or search the register.');}}
    return [Panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      TextField(decoration:InputDecoration(labelText:'Scan or enter label identifier',errorText:error),onChanged:(v)=>code=v,onSubmitted:(_)=>find()),
      const SizedBox(height:16),FilledButton(onPressed:find,child:const Text('Find file'))]))];});
}
