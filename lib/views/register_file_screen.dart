import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../providers/registry_provider.dart';
import 'file_register_screen.dart';
import 'widgets/registry_widgets.dart';

class RegisterFileScreen extends ConsumerStatefulWidget {
  const RegisterFileScreen({super.key});
  @override
  ConsumerState<RegisterFileScreen> createState() => _RegisterFileState();
}

class _RegisterFileState extends ConsumerState<RegisterFileScreen> {
  final form = GlobalKey<FormState>();
  final values = <String, dynamic>{};

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    form.currentState!.save();
    final file = await ref.read(authProvider).save('files',values);
    if (!mounted) return;
    ref.invalidate(registryProvider);
    context.go("/files/${file['id']}");
  }

  Widget field(String key,String label,String hint) => Column(
    crossAxisAlignment:CrossAxisAlignment.start,
    children:[
      Text(label,style:const TextStyle(fontWeight:FontWeight.w600,color:pine)),
      const SizedBox(height:6),
      TextFormField(
        initialValue:key=='year'?DateTime.now().year.toString():null,
        keyboardType:key=='year'?TextInputType.number:TextInputType.text,
        textInputAction:TextInputAction.next,
        decoration:InputDecoration(hintText:hint,filled:true,fillColor:Colors.white,
          contentPadding:const EdgeInsets.symmetric(horizontal:14,vertical:12),
          border:OutlineInputBorder(borderRadius:BorderRadius.circular(12)),
          enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:const BorderSide(color:line))),
        validator:(value){
          final text=(value??'').trim();
          if(text.isEmpty)return 'Enter the ${label.toLowerCase()}.';
          if(key=='year'){
            final year=int.tryParse(text);
            if(year==null||year<1900||year>2100)return 'Use a year from 1900 to 2100.';
          } else if(text.length>(key=='shelf'?255:64)) {
            return 'Use a shorter value.';
          }
          return null;
        },
        onSaved:(v)=>values[key]=key=='year'?int.parse(v!.trim()):v!.trim(),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => Stack(children:[
    const Positioned.fill(child:ExcludeFocus(child:ExcludeSemantics(child:IgnorePointer(child:FileRegisterScreen())))),
    const ModalBarrier(dismissible:false,color:Color(0x650d241c)),
    Center(child:SingleChildScrollView(padding:const EdgeInsets.all(16),child:ConstrainedBox(
      constraints:const BoxConstraints(maxWidth:600),child:Material(
        elevation:10,color:Colors.white,borderRadius:BorderRadius.circular(22),
        child:Padding(padding:const EdgeInsets.all(22),child:Form(key:form,child:Column(
          crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Row(children:[const CircleAvatar(backgroundColor:Color(0xffe5f2e9),child:Icon(Icons.create_new_folder_outlined,color:pine)),
              const SizedBox(width:12),const Expanded(child:Fact('Nyamira Law Courts','New case file')),
              IconButton(tooltip:'Close',onPressed:()=>context.go('/files'),icon:const Icon(Icons.close))]),
            const Divider(height:32),
            LayoutBuilder(builder:(context,box){
              final width=box.maxWidth>=440?(box.maxWidth-14)/2:box.maxWidth;
              return Wrap(spacing:14,runSpacing:14,children:[
                for(final (key,label,hint) in [
                  ('court','Court level','High Court'),('division','Division','Civil'),
                  ('category','Case category','Civil appeal'),('number','Case reference','HCCA E028'),
                  ('year','Case year','2023'),('shelf','Home shelf','Archive A / Shelf 02'),
                ]) SizedBox(width:width,child:field(key,label,hint)),
              ]);
            }),
            const Divider(height:36),
            Wrap(alignment:WrapAlignment.end,spacing:10,runSpacing:8,children:[
              OutlinedButton(onPressed:()=>context.go('/files'),child:const Text('Cancel')),
              SaveButton('Create file',save),
            ]),
          ],
        ))),
      ),
    ))),
  ]);
}
