import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/registry.dart';
import '../models/staff_user.dart';
import '../providers/auth_provider.dart';
import 'widgets/registry_widgets.dart';

class FileRegisterScreen extends ConsumerStatefulWidget {
  const FileRegisterScreen({super.key,this.initialQuery='',this.initialFilter='All'});
  final String initialQuery, initialFilter;
  @override
  ConsumerState<FileRegisterScreen> createState()=>_RegisterState();
}

class _RegisterState extends ConsumerState<FileRegisterScreen>{
  late String query=widget.initialQuery.toLowerCase();
  late String filter=widget.initialFilter;
  bool alphabetical=false;
  int page=0;
  static const perPage=8;

  @override
  Widget build(BuildContext context)=>RegistryPage('File register',(data){
    final rows=data.files.where((file){
      final matchesStatus=filter=='All'||data.status(file)==filter;
      final index="${reference(file)} ${file['shelf']} ${file['location']}".toLowerCase();
      return matchesStatus && index.contains(query);
    }).toList();
    if(alphabetical) rows.sort((a,b)=>reference(a).compareTo(reference(b)));
    final pages=math.max(1,(rows.length/perPage).ceil());
    final current=math.min(page,pages-1);
    return [
      Panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        LayoutBuilder(builder:(context,box)=>Wrap(spacing:10,runSpacing:10,crossAxisAlignment:WrapCrossAlignment.center,children:[
          SizedBox(width:math.min(340.0,box.maxWidth),child:TextFormField(
            initialValue:widget.initialQuery,decoration:searchStyle('Search reference, shelf or desk'),
            onChanged:(value)=>setState((){query=value.trim().toLowerCase();page=0;}))),
          OutlinedButton.icon(onPressed:()=>setState((){alphabetical=!alphabetical;page=0;}),
            icon:const Icon(Icons.sort,size:18),label:Text(alphabetical?'Reference A–Z':'Newest first')),
          if(ref.read(authProvider).user?.role==StaffRole.manager)
            FilledButton.icon(onPressed:()=>context.go('/files/new'),icon:const Icon(Icons.add,size:18),label:const Text('New file')),
        ])),
        const Divider(height:24,color:line),
        Wrap(spacing:7,runSpacing:4,children:[
          for(final status in ['All','In storage','Issued','Pending handover'])
            ChoiceChip(label:Text(status),selected:filter==status,showCheckmark:false,
              selectedColor:pine,backgroundColor:Colors.white,
              labelStyle:TextStyle(color:filter==status?Colors.white:muted,fontWeight:FontWeight.w600),
              shape:const StadiumBorder(),side:BorderSide(color:filter==status?pine:line),
              onSelected:(_)=>setState((){filter=status;page=0;})),
        ]),
      ])),
      fileRows(rows.skip(current*perPage).take(perPage),data),
      Wrap(alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,children:[
        Text(rows.isEmpty?'0 files':'${current*perPage+1}–${math.min(rows.length,(current+1)*perPage)} of ${rows.length} files',
          style:const TextStyle(color:muted)),
        Row(mainAxisSize:MainAxisSize.min,children:[
          IconButton(tooltip:'Previous page',onPressed:current>0?()=>setState(()=>page=current-1):null,icon:const Icon(Icons.chevron_left)),
          Text('${current+1} / $pages'),
          IconButton(tooltip:'Next page',onPressed:current+1<pages?()=>setState(()=>page=current+1):null,icon:const Icon(Icons.chevron_right)),
        ]),
      ]),
    ];
  });
}
