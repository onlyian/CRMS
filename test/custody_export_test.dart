import 'dart:convert';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/controllers/custody_report.dart';
import '../lib/models/registry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final populated in [false, true]) {
    test('Exports open with ${populated ? "populated" : "empty"} sections', () async {
      final data = Registry({
        'files': <Entry>[
          if (populated) {'id':1,'year':2022,'number':'HCCA E012','shelf':'A2',
            'holder':7,'location':'Desk 4','due':null},
        ],
        'people': <Entry>[{'id':7,'name':'Test Officer'}, {'id':8,'name':'Test Manager'}],
        'requests': <Entry>[],
        'handovers': <Entry>[
          if (populated) {'id':3,'file_id':1,'kind':'Return','status':'Pending',
            'sender':7,'recipient':8,'destination':'A2'},
        ],
      });
      final report = CustodyReport(data, DateTime(2026,12,3,10,30));
      final book = Excel.decodeBytes(report.excelBytes());
      expect(book.tables.keys, containsAll(['Summary','Outstanding','Pending handovers']));
      expect(book['Outstanding'].maxRows, populated ? 2 : 1);
      expect(book['Pending handovers'].maxRows, populated ? 2 : 1);
      if (populated) {
        expect(book['Outstanding'].rows[1][0]!.value.toString(), 'HCCA E012 / 2022');
        expect(book['Pending handovers'].rows[1][1]!.value.toString(), 'Return');
      }
      final pdf = await report.pdfBytes();
      expect(ascii.decode(pdf.sublist(0,5)), '%PDF-');
    });
  }
}
