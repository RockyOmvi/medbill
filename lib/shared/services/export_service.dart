import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../shared/domain/models/bill.dart';
import '../../features/store/models/store.dart';

class ExportService {
  Future<File> exportBillToPdf(Bill bill, Store store) async {
    final pdf = pw.Document();

    // Add store logo if available
    // final storeImage = store.logoPath != null ? await imageFromPath(store.logoPath!) : null;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(store.name,
                        style: pw.TextStyle(
                            fontSize: 20, fontWeight: pw.FontWeight.bold)),
                    pw.Text(store.address,
                        style: const pw.TextStyle(fontSize: 10)),
                    pw.Text('Phone: ${store.phone}',
                        style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    if (store.dlNumber != null)
                      pw.Text('DL No: ${store.dlNumber}',
                          style: const pw.TextStyle(fontSize: 10)),
                    if (store.gstNumber != null)
                      pw.Text('GST No: ${store.gstNumber}',
                          style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ],
            ),
            pw.Divider(),
            pw.SizedBox(height: 20),

            // Bill Details
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (bill.type == BillType.patient)
                      pw.Text('Patient: ${bill.patientName ?? "N/A"}')
                    else
                      pw.Text('Distributor: ${bill.distributorName ?? "N/A"}'),
                    if (bill.billNumber != null)
                      pw.Text('Bill No: ${bill.billNumber}'),
                  ],
                ),
                pw.Text(
                    'Date: ${bill.date.day}/${bill.date.month}/${bill.date.year}'),
              ],
            ),
            pw.SizedBox(height: 20),

            // Bill Image if available
            if (bill.imagePath != null) ...[
              pw.Center(
                child: pw.Image(
                  pw.MemoryImage(File(bill.imagePath!).readAsBytesSync()),
                  height: 200,
                ),
              ),
              pw.SizedBox(height: 20),
            ],

            // Amount Details
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Total Amount:'),
                      pw.Text('₹${bill.totalAmount}'),
                    ],
                  ),
                  if (bill.adjustedAmount != null) ...[
                    pw.Divider(),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Adjusted Amount:'),
                        pw.Text('₹${bill.adjustedAmount}'),
                      ],
                    ),
                    if (bill.adjustmentNote != null)
                      pw.Text('Note: ${bill.adjustmentNote}',
                          style: const pw.TextStyle(fontSize: 10)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );

    // Save the PDF
    final output = await getTemporaryDirectory();
    final file = File(
        '${output.path}/${bill.type == BillType.patient ? "patient" : "distributor"}_bill_${bill.id}.pdf');
    await file.writeAsBytes(await pdf.save());

    return file;
  }

  Future<File> exportBillReport({
    required List<Bill> bills,
    required Store store,
    required DateTime startDate,
    required DateTime endDate,
    required BillType type,
  }) async {
    final pdf = pw.Document();

    final totalAmount = bills.fold<double>(
        0, (sum, bill) => sum + (bill.adjustedAmount ?? bill.totalAmount));
    final adjustedBills =
        bills.where((bill) => bill.adjustedAmount != null).length;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          // Header
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(store.name,
                        style: pw.TextStyle(
                            fontSize: 20, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 5),
                    pw.Text(
                        '${type == BillType.patient ? "Patient" : "Distributor"} Bills Report',
                        style: const pw.TextStyle(fontSize: 14)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                        'From: ${startDate.day}/${startDate.month}/${startDate.year}'),
                    pw.Text(
                        'To: ${endDate.day}/${endDate.month}/${endDate.year}'),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 20),

          // Summary
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: [
                pw.Column(
                  children: [
                    pw.Text('Total Bills'),
                    pw.Text('${bills.length}',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Text('Total Amount'),
                    pw.Text('₹$totalAmount',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Text('Adjusted Bills'),
                    pw.Text('$adjustedBills',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 20),

          // Bills Table
          pw.Table(
            border: null,
            children: [
              // Header row
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                  borderRadius: pw.BorderRadius.all(pw.Radius.circular(2)),
                  color: PdfColors.grey300,
                ),
                children: [
                  pw.Container(
                    height: 25,
                    alignment: pw.Alignment.centerLeft,
                    child: pw.Text('Bill ID', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Container(
                    height: 25,
                    alignment: pw.Alignment.centerLeft,
                    child: pw.Text('Date', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Container(
                    height: 25,
                    alignment: pw.Alignment.centerLeft,
                    child: pw.Text('Amount', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  ),
                ],
              ),
              // Add data rows here
            ],
            // Table styling
            columnWidths: {
              0: const pw.FlexColumnWidth(2),
              1: const pw.FlexColumnWidth(1),
              2: const pw.FlexColumnWidth(1),
            },
          ),
          
          // Create data rows dynamically
          pw.SizedBox(height: 10),
          
          // Bills data
          pw.Table(
            border: null,
            columnWidths: {
              0: const pw.FlexColumnWidth(1),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(1),
            },
            children: [
              // Header row
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                  color: PdfColors.grey200,
                ),
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text(
                      'Date',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text(
                      type == BillType.patient ? 'Patient Name' : 'Distributor',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text(
                      'Amount',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                ],
              ),
              
              // Generate data rows
              ...bills.map((bill) {
              if (type == BillType.patient) {
                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('${bill.date.day}/${bill.date.month}/${bill.date.year}'),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text(bill.patientName ?? 'N/A'),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('₹${bill.totalAmount}'),
                      ),
                    ],
                  );
              } else {
                return pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(5),
                      child: pw.Text('${bill.date.day}/${bill.date.month}/${bill.date.year}'),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(5),
                      child: pw.Text(bill.distributorName ?? 'N/A'),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(5),
                      child: pw.Text('₹${bill.totalAmount}'),
                    ),
                  ],
                );
              }
            }),
            ],
          ),
        ],
      ),
    );

    // Save the PDF
    final output = await getTemporaryDirectory();
    final file = File(
        '${output.path}/${type == BillType.patient ? "patient" : "distributor"}_report_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await pdf.save());

    return file;
  }
}
