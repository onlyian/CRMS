import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/registry.dart';
import 'widgets/registry_widgets.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});
  @override
  Widget build(BuildContext context)=>RegistryPage('Custody report',(data){
    final outstanding=data.files.where((f)=>f['holder']!=null);
    final pending=data.moves.where((m)=>m['status']=='Pending');
    return [Align(alignment:Alignment.centerRight,child:OutlinedButton.icon(icon:const Icon(Icons.print_outlined),label:const Text('Print report'),onPressed:()async{
      await Printing.layoutPdf(onLayout:(format)async{
        final doc=pw.Document();
        doc.addPage(pw.MultiPage(pageFormat:format,build:(_)=>[
          pw.Header(text:'Nyamira Law Courts / Custody report'),pw.Text(DateTime.now().toLocal().toString().split('.').first),
          pw.Header(text:'Outstanding files (${outstanding.length})'),
          for(final f in outstanding)pw.Bullet(text:"${reference(f)} | ${data.person(f['holder'])} | ${f['location']} | Due: ${f['due']??'unspecified'}"),
          pw.Header(text:'Pending handovers (${pending.length})'),
          for(final m in pending)pw.Bullet(text:"${reference(data.file(m['file_id'])!)} | ${m['kind']} | ${data.person(m['recipient'])} | ${m['destination']}"),
        ]));return doc.save();
      });
    })),
      ListTile(title:Text('Outstanding files · ${outstanding.length}')),fileRows(outstanding,data),
      ListTile(title:Text('Pending handovers · ${pending.length}')),fileRows(data.files.where((f)=>data.pending(f['id'])!=null),data)];
  });
}
