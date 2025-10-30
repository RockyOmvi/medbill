import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final pdfServiceProvider = Provider<PDFService>((ref) {
  return PDFService();
});

class PDFService {
  // Generate patient bill
  Future<File> generatePatientBill({
    required Map<String, dynamic> storeDetails,
    required Map<String, dynamic> billDetails,
    required List<Map<String, dynamic>> items,
  }) async {
    final pdf = pw.Document();

    // Load font
    final font = await PdfGoogleFonts.nunitoRegular();
    final boldFont = await PdfGoogleFonts.nunitoBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header with store details
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(storeDetails['name'], style: pw.TextStyle(font: boldFont, fontSize: 20)),
                      pw.Text(storeDetails['address'], style: pw.TextStyle(font: font, fontSize: 10)),
                      pw.Text('Phone: ${storeDetails['phone']}', style: pw.TextStyle(font: font, fontSize: 10)),
                      if (storeDetails['dl_number'] != null)
                        pw.Text('DL No: ${storeDetails['dl_number']}', style: pw.TextStyle(font: font, fontSize: 10)),
                      if (storeDetails['gst_number'] != null)
                        pw.Text('GST No: ${storeDetails['gst_number']}', style: pw.TextStyle(font: font, fontSize: 10)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('INVOICE', style: pw.TextStyle(font: boldFont, fontSize: 24)),
                      pw.Text('Date: ${_formatDate(billDetails['bill_date'])}',
                          style: pw.TextStyle(font: font, fontSize: 10)),
                      pw.Text('Invoice No: ${billDetails['id']}',
                          style: pw.TextStyle(font: font, fontSize: 10)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),

              // Patient Details
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.black),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Patient Details:', style: pw.TextStyle(font: boldFont)),
                        pw.Text('Name: ${billDetails['patient_name']}',
                            style: pw.TextStyle(font: font)),
                        if (billDetails['patient_phone'] != null)
                          pw.Text('Phone: ${billDetails['patient_phone']}',
                              style: pw.TextStyle(font: font)),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Items Table
              pw.Table(
                border: pw.TableBorder.all(),
                columnWidths: {
                  0: const pw.FlexColumnWidth(1),
                  1: const pw.FlexColumnWidth(4),
                  2: const pw.FlexColumnWidth(1),
                  3: const pw.FlexColumnWidth(2),
                  4: const pw.FlexColumnWidth(2),
                },
                children: [
                  // Table Header
                  pw.TableRow(
                    decoration: pw.BoxDecoration(color: PdfColors.grey300),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Sr.', style: pw.TextStyle(font: boldFont)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Item', style: pw.TextStyle(font: boldFont)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Qty', style: pw.TextStyle(font: boldFont)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Price', style: pw.TextStyle(font: boldFont)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Amount', style: pw.TextStyle(font: boldFont)),
                      ),
                    ],
                  ),
                  // Item Rows
                  ...items.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    return pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(5),
                          child: pw.Text('${index + 1}', style: pw.TextStyle(font: font)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(5),
                          child: pw.Text(item['name'], style: pw.TextStyle(font: font)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(5),
                          child: pw.Text('${item['quantity']}',
                              style: pw.TextStyle(font: font)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(5),
                          child: pw.Text(_formatCurrency(item['unit_price']),
                              style: pw.TextStyle(font: font)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(5),
                          child: pw.Text(
                              _formatCurrency(item['quantity'] * item['unit_price']),
                              style: pw.TextStyle(font: font)),
                        ),
                      ],
                    );
                  }),
                ],
              ),
              pw.SizedBox(height: 20),

              // Total Section
              pw.Container(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.end,
                      children: [
                        pw.Text('Subtotal: ', style: pw.TextStyle(font: font)),
                        pw.Text(_formatCurrency(billDetails['total_amount']),
                            style: pw.TextStyle(font: boldFont)),
                      ],
                    ),
                    if (billDetails['discount'] != null && billDetails['discount'] > 0)
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.end,
                        children: [
                          pw.Text('Discount: ', style: pw.TextStyle(font: font)),
                          pw.Text(_formatCurrency(billDetails['discount']),
                              style: pw.TextStyle(font: boldFont)),
                        ],
                      ),
                    pw.Divider(),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.end,
                      children: [
                        pw.Text('Total: ', style: pw.TextStyle(font: boldFont)),
                        pw.Text(
                            _formatCurrency(billDetails['total_amount'] -
                                (billDetails['discount'] ?? 0)),
                            style: pw.TextStyle(font: boldFont)),
                      ],
                    ),
                  ],
                ),
              ),

              // Footer
              pw.Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: pw.Column(
                  children: [
                    pw.Divider(),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Thank you for your business!',
                      style: pw.TextStyle(font: font, fontSize: 10),
                      textAlign: pw.TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    // Save PDF
    final output = await getTemporaryDirectory();
    final file = File(
        '${output.path}/bill_${billDetails['id']}_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  // Print PDF
  Future<void> printPDF(File file) async {
    await Printing.layoutPdf(onLayout: (_) => file.readAsBytes());
  }

  // Share PDF
  Future<void> sharePDF(File file) async {
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Bill ${file.path.split('_')[1]}',
    );
  }

  // Helper function to format currency
  String _formatCurrency(dynamic amount) {
    final formatter = NumberFormat.currency(
      symbol: '₹',
      locale: 'en_IN',
      decimalDigits: 2,
    );
    return formatter.format(amount);
  }

  // Helper function to format date
  String _formatDate(String date) {
    final dateTime = DateTime.parse(date);
    final formatter = DateFormat('dd/MM/yyyy');
    return formatter.format(dateTime);
  }
}