import 'package:flutter/material.dart';
import 'package:file_saver/file_saver.dart';
import '../controllers/custody_report.dart';
import '../models/registry.dart';
import 'widgets/registry_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsState();
}
class _ReportsState extends State<ReportsScreen> {
  String section='Outstanding files';
  bool exporting=false;

  Future<void> saveReport(Registry data,{required bool excel}) async {
    if(exporting)return;
    setState(()=>exporting=true);
    try {
      final report=CustodyReport(data,DateTime.now());
      final bytes=excel?report.excelBytes():await report.pdfBytes();
      final path=await FileSaver.instance.saveFile(name:report.filename,bytes:bytes,
        ext:excel?'xlsx':'pdf',mimeType:MimeType.custom,
        customMimeType:excel?'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet':'application/pdf');
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(path.isEmpty?'Export sent to your device.':path)));
    } catch(e) {
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Export failed: $e')));
    } finally {
      if(mounted)setState(()=>exporting=false);
    }
  }

  @override
  Widget build(BuildContext context)=>RegistryPage('Custody report',(data){
    final loans=data.files.where((f)=>f['holder']!=null);
    final waiting=data.files.where((f)=>data.pending(f['id'])!=null);
    return [
      Panel(Wrap(alignment:WrapAlignment.spaceBetween,runSpacing:14,spacing:14,crossAxisAlignment:WrapCrossAlignment.center,children:[
        Fact('Report scope','Outstanding files and pending handovers'),
        Wrap(spacing:8,runSpacing:8,children:[
          OutlinedButton.icon(onPressed:exporting?null:()=>saveReport(data,excel:false),icon:const Icon(Icons.picture_as_pdf_outlined),label:const Text('Export PDF')),
          FilledButton.icon(onPressed:exporting?null:()=>saveReport(data,excel:true),icon:const Icon(Icons.grid_on),label:const Text('Export Excel')),
        ]),
      ])),
      Wrap(spacing:8,children:[for(final (name,count) in [('Outstanding files',loans.length),('Pending handovers',waiting.length)])
        ChoiceChip(label:Text('$name · $count'),selected:name==section,onSelected:(_)=>setState(()=>section=name))]),
      const SizedBox(height:12),fileRows(section=='Outstanding files'?loans:waiting,data),
    ];
  });
}
