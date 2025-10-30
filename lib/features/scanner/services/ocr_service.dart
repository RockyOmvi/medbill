import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../../../shared/domain/models/bill.dart';

class OCRService {
  final TextRecognizer _textRecognizer = TextRecognizer();

  Future<String> extractTextFromImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      
      return recognizedText.text;
    } catch (e) {
      debugPrint('Error extracting text: $e');
      throw Exception('Failed to extract text from image: $e');
    }
  }

  Future<Bill> processBillText(String text) async {
    try {
      // Simple parsing logic - in a real app, this would use more sophisticated NLP
      final lines = text.split('\n');
      
      // Extract basic information
      String patientName = '';
      double totalAmount = 0;
      DateTime date = DateTime.now();
      
      for (final line in lines) {
        if (line.toLowerCase().contains('patient') && line.contains(':')) {
          patientName = line.split(':').last.trim();
        } else if (line.toLowerCase().contains('doctor') && line.contains(':')) {
          // Skip doctor name extraction for now
        } else if (line.toLowerCase().contains('total') && line.contains(':')) {
          final amountStr = line.split(':').last.trim().replaceAll(RegExp(r'[^\d.]'), '');
          totalAmount = double.tryParse(amountStr) ?? 0;
        } else if (line.toLowerCase().contains('date') && line.contains(':')) {
          final dateStr = line.split(':').last.trim();
          try {
            date = DateTime.parse(dateStr);
          } catch (_) {
            // Keep default date if parsing fails
          }
        }
      }
      
      // Create a basic bill object
      return Bill(
        storeId: 1, // Store ID should be retrieved from current store provider
        type: BillType.patient,
        patientName: patientName.isNotEmpty ? patientName : 'Unknown Patient',
        date: date,
        totalAmount: totalAmount,
        items: [], // Would need more sophisticated parsing for line items
        paymentStatus: 'pending',
        adjustmentNote: 'Extracted from OCR',
      );
    } catch (e) {
      debugPrint('Error processing bill text: $e');
      throw Exception('Failed to process bill text: $e');
    }
  }
}