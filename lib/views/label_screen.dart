import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/registry.dart';
import 'widgets/registry_widgets.dart';

class LabelScreen extends StatelessWidget {
  const LabelScreen(this.id,{super.key});
  final int id;
  @override
  Widget build(BuildContext context)=>RegistryPage('Shelf label',(data){
    final f=data.file(id);
    if(f==null)return [const Text('File not found.')];
    final code=f['label'] as String;
    return [Panel(Column(children:[
      Text(f['station']),Text(reference(f),style:Theme.of(context).textTheme.headlineMedium),
      Text("${f['court']} · ${f['division']} · Shelf ${f['shelf']}"),
      QrImageView(data:code,size:160),SelectableText(code),
      const SizedBox(height:16),OutlinedButton.icon(icon:const Icon(Icons.print_outlined),label:const Text('Print label'),onPressed:()async{
        await Printing.layoutPdf(onLayout:(format)async{
          final doc=pw.Document();
          doc.addPage(pw.Page(pageFormat:format,build:(_)=>pw.Column(children:[
            pw.Text(f['station']),pw.Text(reference(f)),pw.Text("${f['court']} / ${f['division']} / Shelf ${f['shelf']}"),
            pw.SizedBox(height:14),pw.BarcodeWidget(data:code,barcode:pw.Barcode.qrCode(),width:100,height:100),pw.Text(code),
          ])));return doc.save();
        });
      })
    ]))];
  });
}
