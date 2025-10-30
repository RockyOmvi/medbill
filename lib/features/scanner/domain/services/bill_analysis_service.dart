import 'dart:io';
import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class BillAnalysisService {
  final _textRecognizer = TextRecognizer();
  
  String? _getApiKey() {
    // In production, get from secure storage or environment variables
    // For now, return null to prevent unauthorized usage
    return const String.fromEnvironment('GEMINI_API_KEY');
  }

  Future<Map<String, dynamic>> analyzeBill(String imagePath) async {
    try {
      final apiKey = _getApiKey();
      if (apiKey == null || apiKey.isEmpty) {
        throw Exception('Gemini API key not configured. Please set GEMINI_API_KEY environment variable.');
      }

      // First, perform OCR on the image
      final inputImage = InputImage.fromFilePath(imagePath);
      await _textRecognizer.processImage(inputImage);

      // Initialize Gemini AI
      final model = GenerativeModel(
        model: 'gemini-pro-vision',
        apiKey: apiKey,
      );

      // Process with Gemini
      final prompt = '''
      Analyze this pharmacy bill image and extract the following information in JSON format:
      {
        "store_name": "Name of the store if present",
        "store_details": {
          "dl_number": "Drug license number if present",
          "gst_number": "GST number if present",
          "address": "Store address if present",
          "phone": "Phone number if present"
        },
        "bill_details": {
          "bill_number": "Bill number if present",
          "bill_date": "Date in YYYY-MM-DD format",
          "total_amount": decimal number,
          "adjusted_amount": decimal number if any handwritten adjustments are present,
          "adjustment_note": "Description of any handwritten modifications"
        },
        "is_distributor_bill": boolean (true if this appears to be from a distributor/wholesaler),
        "items": [
          {
            "name": "Medicine/item name",
            "quantity": number,
            "price": decimal number
          }
        ]
      }

      Pay special attention to:
      1. Handwritten adjustments to the total amount
      2. Any signatures or date modifications
      3. Whether this is a patient bill or distributor bill
      4. The format and style of the bill to determine its type
      ''';

      final content = [
        Content.text(prompt),
        Content.data('image/jpeg', File(imagePath).readAsBytesSync()),
      ];

      final response = await model.generateContent(content);
      final jsonString = response.text?.trim() ?? '{}';
      
      // Parse the JSON response
      // Note: In a production environment, we'd need to handle malformed JSON
      return Map<String, dynamic>.from(jsonDecode(jsonString));
    } finally {
      _textRecognizer.close();
    }
  }

  Future<String> validateBillContent(Map<String, dynamic> analysis) async {
    final apiKey = _getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('Gemini API key not configured. Please set GEMINI_API_KEY environment variable.');
    }

    final model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: apiKey,
    );

    final prompt = '''
    Review this pharmacy bill analysis and identify any potential issues or inconsistencies:
    ${jsonEncode(analysis)}

    Consider:
    1. Are the amounts reasonable for a pharmacy bill?
    2. Are there any suspicious modifications?
    3. Does the bill follow standard pharmacy billing practices?
    4. Are there any mathematical discrepancies?
    
    Provide a brief assessment of the bill's validity.
    ''';

    final response = await model.generateContent([Content.text(prompt)]);
    return response.text ?? 'Validation completed';
  }
}