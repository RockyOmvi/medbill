import 'package:google_generative_ai/google_generative_ai.dart';
import 'dart:convert';
import '../../../../core/services/settings_service.dart';

class MedicineIntelligenceService {
  final SettingsService _settingsService;

  MedicineIntelligenceService(this._settingsService);

  Future<Map<String, dynamic>> analyzeMedicineInteractions(List<String> medicines) async {
    final apiKey = await _settingsService.getGeminiApiKey();
    if (apiKey == null) throw Exception('Gemini API key not configured');

    final model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: apiKey,
    );

    final prompt = '''
    Analyze the following medicines for potential interactions and provide information about:
    1. Drug-drug interactions
    2. Common side effects
    3. Recommended dosage gaps
    4. Contraindications
    5. Alternative medicines

    Medicines: ${medicines.join(", ")}

    Please provide the response in JSON format with the following structure:
    {
      "interactions": [
        {
          "medicine1": "name",
          "medicine2": "name",
          "severity": "high/medium/low",
          "description": "interaction details"
        }
      ],
      "sideEffects": {
        "medicineName": ["effect1", "effect2"]
      },
      "dosageGaps": {
        "medicineName": "recommended gap"
      },
      "contraindications": {
        "medicineName": ["condition1", "condition2"]
      },
      "alternatives": {
        "medicineName": ["alt1", "alt2"]
      }
    }
    ''';

    final response = await model.generateContent([Content.text(prompt)]);
    return Map<String, dynamic>.from(jsonDecode(response.text ?? '{}'));
  }

  Future<Map<String, dynamic>> getPriceAnalysis(String medicineName) async {
    final apiKey = await _settingsService.getGeminiApiKey();
    if (apiKey == null) throw Exception('Gemini API key not configured');

    final model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: apiKey,
    );

    final prompt = '''
    Analyze the market price for medicine: $medicineName

    Provide information about:
    1. Average market price
    2. Price range
    3. Generic alternatives
    4. Price trends
    5. Cost-saving recommendations

    Format the response as JSON with:
    {
      "marketPrice": {
        "average": number,
        "range": {
          "min": number,
          "max": number
        }
      },
      "generics": [
        {
          "name": "string",
          "price": number,
          "manufacturer": "string"
        }
      ],
      "trends": {
        "currentTrend": "increasing/stable/decreasing",
        "yearlyChange": "percentage"
      },
      "recommendations": [
        "recommendation1",
        "recommendation2"
      ]
    }
    ''';

    final response = await model.generateContent([Content.text(prompt)]);
    return Map<String, dynamic>.from(jsonDecode(response.text ?? '{}'));
  }

  Future<Map<String, dynamic>> getExpiryTrackingInfo(String medicineName, String batchNumber) async {
    final apiKey = await _settingsService.getGeminiApiKey();
    if (apiKey == null) throw Exception('Gemini API key not configured');

    final model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: apiKey,
    );

    final prompt = '''
    Provide standard expiry information for:
    Medicine: $medicineName
    Batch Number: $batchNumber

    Include:
    1. Standard shelf life
    2. Storage conditions
    3. Special handling requirements
    4. Early disposal indicators
    5. Stability after opening

    Format as JSON:
    {
      "shelfLife": {
        "duration": "string",
        "specialConditions": ["condition1", "condition2"]
      },
      "storage": {
        "temperature": "range",
        "humidity": "range",
        "lightSensitivity": "yes/no",
        "specialInstructions": ["instruction1", "instruction2"]
      },
      "postOpening": {
        "stability": "duration",
        "signs": ["sign1", "sign2"]
      }
    }
    ''';

    final response = await model.generateContent([Content.text(prompt)]);
    return Map<String, dynamic>.from(jsonDecode(response.text ?? '{}'));
  }
}