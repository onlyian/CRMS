import 'dart:typed_data';
import 'package:excel/excel.dart' as xl;
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/registry.dart';

/// The two export formats use the same rows from one registry snapshot.
class CustodyReport {
  CustodyReport(Registry data, this.generatedAt)
      : registered = data.files.length,
        outstanding = [
          for (final f in data.files.where((f) => f['holder'] != null))
            <String>[reference(f), data.person(f['holder']), f['location'], f['shelf'], f['due'] ?? ''],
        ],
        pending = [
          for (final m in data.moves.where((m) => m['status'] == 'Pending'))
            <String>[reference(data.file(m['file_id'])!), m['kind'], data.person(m['sender']),
              data.person(m['recipient']), m['destination']],
        ];

  final DateTime generatedAt;
  final int registered;
  final List<List<String>> outstanding, pending;
  static const loanHeaders = ['Case reference', 'Custodian', 'Confirmed location', 'Home shelf', 'Due date'];
  static const moveHeaders = ['Case reference', 'Movement', 'From', 'Recipient', 'Destination'];
  String get timestamp => generatedAt.toLocal().toString().substring(0, 16);
  String get filename => 'Nyamira-Custody-${timestamp.replaceAll(':', '').replaceAll(' ', '-')}';

  Future<Uint8List> pdfBytes() async {
    final serif = pw.Font.ttf(await rootBundle.load('assets/fonts/DejaVuSerif.ttf'));
    const green = PdfColor.fromInt(0xff173d30);
    const pale = PdfColor.fromInt(0xffeef5f0);
    final doc = pw.Document(title:'Custody report', author:'Nyamira Law Courts');
    List<pw.Widget> section(String title, List<String> columns, List<List<String>> rows) => [
      pw.Padding(padding:const pw.EdgeInsets.only(top:16,bottom:7),
        child:pw.Text('$title  (${rows.length})',style:pw.TextStyle(font:serif,fontSize:16,color:green))),
      if(rows.isEmpty) pw.Text('No records at the time of export.')
      else pw.TableHelper.fromTextArray(
        headers:columns, data:rows,
        columnWidths:{for(var i=0;i<columns.length;i++) i:pw.FlexColumnWidth(i==0?2.1:1)},
        border:null, cellPadding:const pw.EdgeInsets.all(6),
        headerAlignment:pw.Alignment.centerLeft,headerDecoration:const pw.BoxDecoration(color:green),
        headerStyle:pw.TextStyle(fontSize:9,fontWeight:pw.FontWeight.bold,color:PdfColors.white),
        cellStyle:pw.TextStyle(fontSize:9,fontFallback:[serif]),
        oddRowDecoration:const pw.BoxDecoration(color:pale),
      ),
    ];
    doc.addPage(pw.MultiPage(
      pageFormat:PdfPageFormat.a4.landscape,margin:const pw.EdgeInsets.all(32),
      maxPages:10000,
      header:(_)=>pw.Container(margin:const pw.EdgeInsets.only(bottom:12),
        padding:const pw.EdgeInsets.only(bottom:6),decoration:const pw.BoxDecoration(
          border:pw.Border(bottom:pw.BorderSide(color:green))),
        child:pw.Row(mainAxisAlignment:pw.MainAxisAlignment.spaceBetween,children:[
          pw.Text('NYAMIRA LAW COURTS',style:pw.TextStyle(color:green,fontWeight:pw.FontWeight.bold,fontSize:10)),
          pw.Text('Physical records office',style:const pw.TextStyle(fontSize:9)),
        ])),
      footer:(ctx)=>pw.Row(mainAxisAlignment:pw.MainAxisAlignment.spaceBetween,children:[
        pw.Text('Generated $timestamp (local time)',style:const pw.TextStyle(fontSize:8)),
        pw.Text('Page ${ctx.pageNumber} of ${ctx.pagesCount}',style:const pw.TextStyle(fontSize:8)),
      ]),
      build:(_)=>[
        pw.Text('Custody report',style:pw.TextStyle(font:serif,fontSize:28,color:green)),
        pw.SizedBox(height:8),
        pw.Container(padding:const pw.EdgeInsets.all(12),color:pale,
          child:pw.Text('$registered registered files     |     ${outstanding.length} outstanding     |     ${pending.length} pending handovers')),
        ...section('Outstanding files',loanHeaders,outstanding),
        ...section('Pending handovers',moveHeaders,pending),
      ],
    ));
    return doc.save();
  }

  Uint8List excelBytes() {
    final book=xl.Excel.createExcel();
    book.rename('Sheet1','Summary');
    final header=xl.CellStyle(bold:true,fontColorHex:xl.ExcelColor.white,
        backgroundColorHex:xl.ExcelColor.fromHexString('FF173D30'));
    void write(String name,List<String> columns,List<List<String>> rows) {
      final sheet=book[name];
      sheet.appendRow(columns.map(xl.TextCellValue.new).toList());
      for(var col=0;col<columns.length;col++){
        sheet.cell(xl.CellIndex.indexByColumnRow(columnIndex:col,rowIndex:0)).cellStyle=header;
        sheet.setColumnWidth(col,col==0?50:27);
      }
      for(final row in rows){
        sheet.appendRow(row.map(xl.TextCellValue.new).toList());
      }
    }
    write('Summary',['Nyamira Law Courts','Custody report'],[
      ['Generated (local time)',timestamp],
    ]);
    for(final (name,count) in [('Registered files',registered),('Outstanding files',outstanding.length),('Pending handovers',pending.length)]){
      book['Summary'].appendRow([xl.TextCellValue(name),xl.IntCellValue(count)]);
    }
    write('Outstanding',loanHeaders,outstanding);
    write('Pending handovers',moveHeaders,pending);
    return Uint8List.fromList(book.encode()!);
  }
}
