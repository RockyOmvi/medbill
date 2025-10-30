import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final medicineIntelligenceServiceProvider = Provider<MedicineIntelligenceService>((ref) {
  const apiKey = String.fromEnvironment('GEMINI_API_KEY');
  if (apiKey.isEmpty) {
    throw Exception('GEMINI_API_KEY is not set.');
  }
  final model = GenerativeModel(
    model: 'gemini-pro',
    apiKey: apiKey,
  );
  return MedicineIntelligenceService(model);
});

class MedicineIntelligenceService {
  final GenerativeModel _model;

  MedicineIntelligenceService(this._model);

  // Analyze bill contents
  Future<Map<String, dynamic>> analyzeBillContent(String text) async {
    try {
      final prompt = '''
        Analyze the following medical bill text and extract key information:
        $text
        
        Please identify:
        1. Medicine names
        2. Quantities
        3. Prices
        4. Total amount
        5. Any discounts
        6. Patient information (if present)
        7. Doctor information (if present)
        
        Format the response as structured data.
      ''';

      final response = await _model.generateContent([Content.text(prompt)]);
      final analysis = response.text;

      if (analysis == null) {
        throw Exception('Failed to get analysis from the model');
      }
      
      // Parse the response into structured data
      return _parseAnalysisResponse(analysis);
    } catch (e) {
      throw Exception('Failed to analyze bill content: $e');
    }
  }

  // Get medicine interactions
  Future<List<Map<String, dynamic>>> getMedicineInteractions(List<String> medicines) async {
    try {
      final prompt = '''
        Analyze potential interactions between these medicines:
        ${medicines.join(', ')}
        
        Please provide:
        1. Any known interactions between these medicines
        2. Severity level of interactions
        3. Recommendations for usage
        
        Format the response as structured data.
      ''';

      final response = await _model.generateContent([Content.text(prompt)]);
      final responseText = response.text;
      if (responseText == null) {
        throw Exception('Failed to get a response from the model');
      }
      return _parseInteractionsResponse(responseText);
    } catch (e) {
      throw Exception('Failed to get medicine interactions: $e');
    }
  }

  // Get medicine information
  Future<Map<String, dynamic>> getMedicineInfo(String medicineName) async {
    try {
      final prompt = '''
        Provide detailed information about this medicine:
        $medicineName
        
        Include:
        1. Generic name
        2. Common brand names
        3. Usage and dosage
        4. Side effects
        5. Precautions
        6. Storage requirements
        7. Typical price range
        
        Format the response as structured data.
      ''';

      final response = await _model.generateContent([Content.text(prompt)]);
      final responseText = response.text;
      if (responseText == null) {
        throw Exception('Failed to get a response from the model');
      }
      return _parseMedicineInfoResponse(responseText);
    } catch (e) {
      throw Exception('Failed to get medicine information: $e');
    }
  }

  // Suggest alternatives
  Future<List<Map<String, dynamic>>> suggestAlternatives(String medicineName) async {
    try {
      final prompt = '''
        Suggest alternative medicines for:
        $medicineName
        
        Include:
        1. Generic alternatives
        2. Different brand options
        3. Price comparisons
        4. Effectiveness comparison
        
        Format the response as structured data.
      ''';

      final response = await _model.generateContent([Content.text(prompt)]);
      final responseText = response.text;
      if (responseText == null) {
        throw Exception('Failed to get a response from the model');
      }
      return _parseAlternativesResponse(responseText);
    } catch (e) {
      throw Exception('Failed to get medicine alternatives: $e');
    }
  }

  // Parse analysis response
  Map<String, dynamic> _parseAnalysisResponse(String response) {
    // Implementation of response parsing logic
    final lines = response.split('\n');
    final result = <String, dynamic>{};
    
    List<Map<String, dynamic>> medicines = [];
    
    for (final line in lines) {
      if (line.contains('Medicine:')) {
        final medicineParts = line.split(':')[1].split(',');
        medicines.add({
          'name': medicineParts[0].trim(),
          'quantity': medicineParts.length > 1 ? medicineParts[1].trim() : null,
          'price': medicineParts.length > 2 ? medicineParts[2].trim() : null,
        });
      } else if (line.contains('Total:')) {
        result['total'] = double.tryParse(line.split(':')[1].trim()) ?? 0.0;
      } else if (line.contains('Patient:')) {
        result['patient'] = line.split(':')[1].trim();
      } else if (line.contains('Doctor:')) {
        result['doctor'] = line.split(':')[1].trim();
      } else if (line.contains('Discount:')) {
        result['discount'] = double.tryParse(line.split(':')[1].trim()) ?? 0.0;
      }
    }
    
    result['medicines'] = medicines;
    return result;
  }

  // Parse interactions response
  List<Map<String, dynamic>> _parseInteractionsResponse(String response) {
    final lines = response.split('\n');
    final interactions = <Map<String, dynamic>>[];
    
    Map<String, dynamic>? currentInteraction;
    
    for (final line in lines) {
      if (line.contains('Interaction between')) {
        if (currentInteraction != null) {
          interactions.add(currentInteraction);
        }
        currentInteraction = {
          'medicines': line.split('between')[1].trim().split(' and '),
          'severity': '',
          'description': '',
          'recommendation': '',
        };
      } else if (currentInteraction != null) {
        if (line.contains('Severity:')) {
          currentInteraction['severity'] = line.split(':')[1].trim();
        } else if (line.contains('Description:')) {
          currentInteraction['description'] = line.split(':')[1].trim();
        } else if (line.contains('Recommendation:')) {
          currentInteraction['recommendation'] = line.split(':')[1].trim();
        }
      }
    }
    
    if (currentInteraction != null) {
      interactions.add(currentInteraction);
    }
    
    return interactions;
  }

  // Parse medicine info response
  Map<String, dynamic> _parseMedicineInfoResponse(String response) {
    final lines = response.split('\n');
    final info = <String, dynamic>{};
    
    String currentSection = '';
    List<String> currentList = [];
    
    for (final line in lines) {
      if (line.startsWith('Generic Name:')) {
        info['genericName'] = line.split(':')[1].trim();
      } else if (line.startsWith('Brand Names:')) {
        currentSection = 'brandNames';
        currentList = [];
      } else if (line.startsWith('Side Effects:')) {
        if (currentSection == 'brandNames') {
          info['brandNames'] = currentList;
        }
        currentSection = 'sideEffects';
        currentList = [];
      } else if (line.startsWith('Precautions:')) {
        if (currentSection == 'sideEffects') {
          info['sideEffects'] = currentList;
        }
        currentSection = 'precautions';
        currentList = [];
      } else if (line.trim().isNotEmpty) {
        currentList.add(line.trim());
      }
    }
    
    if (currentSection == 'precautions') {
      info['precautions'] = currentList;
    }
    
    return info;
  }

  // Parse alternatives response
  List<Map<String, dynamic>> _parseAlternativesResponse(String response) {
    final lines = response.split('\n');
    final alternatives = <Map<String, dynamic>>[];
    
    Map<String, dynamic>? currentAlternative;
    
    for (final line in lines) {
      if (line.startsWith('Alternative:')) {
        if (currentAlternative != null) {
          alternatives.add(currentAlternative);
        }
        currentAlternative = {
          'name': line.split(':')[1].trim(),
          'type': '',
          'price': '',
          'effectiveness': '',
        };
      } else if (currentAlternative != null) {
        if (line.contains('Type:')) {
          currentAlternative['type'] = line.split(':')[1].trim();
        } else if (line.contains('Price:')) {
          currentAlternative['price'] = line.split(':')[1].trim();
        } else if (line.contains('Effectiveness:')) {
          currentAlternative['effectiveness'] = line.split(':')[1].trim();
        }
      }
    }
    
    if (currentAlternative != null) {
      alternatives.add(currentAlternative);
    }
    
    return alternatives;
  }
}