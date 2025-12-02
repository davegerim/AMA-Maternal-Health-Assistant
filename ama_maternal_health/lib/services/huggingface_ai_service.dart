import 'dart:convert';
import 'package:http/http.dart' as http;

class HuggingFaceAIService {
  static const String _baseUrl = 'https://api-inference.huggingface.co/models';

  // Using a medical/health model that's publicly available
  static const String _model = 'microsoft/DialoGPT-medium';

  // Alternative models we can try if needed:
  // 'gpt2' - General purpose
  // 'microsoft/DialoGPT-medium' - Conversational
  // 'facebook/blenderbot-400M-distill' - Conversational

  static Future<Map<String, dynamic>> analyzeSymptoms({
    required String symptoms,
    List<String> selectedSymptoms = const [],
    String? pregnancyWeek,
    String? trimester,
  }) async {
    try {
      // Build the prompt for symptom analysis
      String prompt = _buildSymptomPrompt(
          symptoms, selectedSymptoms, pregnancyWeek, trimester);

      final response = await http.post(
        Uri.parse('$_baseUrl/$_model'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'inputs': prompt,
          'parameters': {
            'max_length': 500,
            'temperature': 0.7,
            'do_sample': true,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseSymptomResponse(data, symptoms, selectedSymptoms);
      } else {
        // If the model is loading, wait and retry
        if (response.statusCode == 503) {
          await Future.delayed(Duration(seconds: 2));
          return await analyzeSymptoms(
            symptoms: symptoms,
            selectedSymptoms: selectedSymptoms,
            pregnancyWeek: pregnancyWeek,
            trimester: trimester,
          );
        }
        throw Exception(
            'Failed to analyze symptoms: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      // Fallback to local analysis if API fails
      return _fallbackSymptomAnalysis(
          symptoms, selectedSymptoms, pregnancyWeek, trimester);
    }
  }

  static String _buildSymptomPrompt(String symptoms,
      List<String> selectedSymptoms, String? pregnancyWeek, String? trimester) {
    String prompt =
        'As a medical AI assistant, analyze these pregnancy symptoms: ';

    if (symptoms.isNotEmpty) {
      prompt += symptoms;
    }

    if (selectedSymptoms.isNotEmpty) {
      if (symptoms.isNotEmpty) prompt += '. ';
      prompt += 'Additional symptoms: ${selectedSymptoms.join(', ')}';
    }

    if (pregnancyWeek != null) {
      prompt += '. Pregnancy week: $pregnancyWeek';
    }

    if (trimester != null) {
      prompt += ' ($trimester trimester)';
    }

    prompt +=
        '. Provide risk assessment (Low/Medium/High), analysis, and 3 recommendations.';

    return prompt;
  }

  static Map<String, dynamic> _parseSymptomResponse(
      dynamic data, String symptoms, List<String> selectedSymptoms) {
    try {
      String aiResponse = '';

      // Handle different response formats from Hugging Face
      if (data is List && data.isNotEmpty) {
        if (data[0] is Map && data[0].containsKey('generated_text')) {
          aiResponse = data[0]['generated_text'];
        } else if (data[0] is String) {
          aiResponse = data[0];
        }
      } else if (data is Map && data.containsKey('generated_text')) {
        aiResponse = data['generated_text'];
      } else if (data is String) {
        aiResponse = data;
      }

      // Extract information from AI response
      return _extractSymptomInfo(aiResponse, symptoms, selectedSymptoms);
    } catch (e) {
      return _fallbackSymptomAnalysis(symptoms, selectedSymptoms, null, null);
    }
  }

  static Map<String, dynamic> _extractSymptomInfo(
      String aiResponse, String symptoms, List<String> selectedSymptoms) {
    // Analyze the AI response to extract structured information
    String riskLevel = 'Medium';
    String analysis = aiResponse;
    List<String> recommendations = [];

    // Determine risk level based on keywords
    String lowerResponse = aiResponse.toLowerCase();
    if (lowerResponse.contains('low risk') ||
        lowerResponse.contains('normal') ||
        lowerResponse.contains('common')) {
      riskLevel = 'Low';
    } else if (lowerResponse.contains('high risk') ||
        lowerResponse.contains('severe') ||
        lowerResponse.contains('emergency')) {
      riskLevel = 'High';
    }

    // Extract recommendations (look for numbered or bullet points)
    List<String> lines = aiResponse.split('\n');
    for (String line in lines) {
      line = line.trim();
      if (line.isNotEmpty &&
          (line.startsWith('-') ||
              line.startsWith('•') ||
              line.startsWith('*') ||
              line.startsWith('1.') ||
              line.startsWith('2.') ||
              line.startsWith('3.') ||
              line.toLowerCase().contains('recommend') ||
              line.toLowerCase().contains('advice'))) {
        recommendations.add(line
            .replaceAll(RegExp(r'^[-•*]\s*'), '')
            .replaceAll(RegExp(r'^\d+\.\s*'), ''));
      }
    }

    // If no recommendations found, create default ones
    if (recommendations.isEmpty) {
      recommendations = [
        'Monitor your symptoms closely',
        'Stay hydrated and get plenty of rest',
        'Contact your healthcare provider if symptoms worsen'
      ];
    }

    // Limit to 3 recommendations
    if (recommendations.length > 3) {
      recommendations = recommendations.take(3).toList();
    }

    return {
      'riskLevel': riskLevel,
      'analysis': analysis,
      'recommendations': recommendations,
      'urgency': riskLevel == 'High' ? 'Within 24 hours' : 'Within a week',
      'symptoms': selectedSymptoms,
      'trimesterConsiderations': 'Continue with regular prenatal care',
      'whenToSeekHelp':
          'Contact your healthcare provider if you have concerns about your symptoms',
    };
  }

  static Map<String, dynamic> _fallbackSymptomAnalysis(String symptoms,
      List<String> selectedSymptoms, String? pregnancyWeek, String? trimester) {
    // Local analysis when API is unavailable
    String riskLevel = 'Medium';
    String analysis =
        'Based on your symptoms, this appears to be a normal pregnancy-related experience. ';

    // Simple risk assessment based on symptoms
    List<String> allSymptoms = [...selectedSymptoms];
    if (symptoms.isNotEmpty) {
      allSymptoms.addAll(symptoms.toLowerCase().split(' '));
    }

    // Check for concerning symptoms
    List<String> concerningSymptoms = [
      'severe',
      'intense',
      'sharp',
      'bleeding',
      'fainting',
      'chest pain'
    ];
    List<String> normalSymptoms = [
      'nausea',
      'fatigue',
      'mild',
      'slight',
      'occasional'
    ];

    int concerningCount = 0;
    int normalCount = 0;

    for (String symptom in allSymptoms) {
      if (concerningSymptoms.any((s) => symptom.contains(s))) {
        concerningCount++;
      }
      if (normalSymptoms.any((s) => symptom.contains(s))) {
        normalCount++;
      }
    }

    if (concerningCount > normalCount) {
      riskLevel = 'High';
      analysis += 'Some of your symptoms may require medical attention. ';
    } else if (normalCount > concerningCount) {
      riskLevel = 'Low';
      analysis += 'Your symptoms appear to be typical pregnancy changes. ';
    } else {
      analysis += 'Your symptoms should be monitored. ';
    }

    List<String> recommendations = [
      'Monitor your symptoms closely',
      'Stay hydrated and get plenty of rest',
      'Contact your healthcare provider if symptoms worsen'
    ];

    if (riskLevel == 'High') {
      recommendations.insert(
          0, 'Schedule a consultation with your healthcare provider');
    }

    return {
      'riskLevel': riskLevel,
      'analysis': analysis,
      'recommendations': recommendations,
      'urgency': riskLevel == 'High' ? 'Within 24 hours' : 'Within a week',
      'symptoms': selectedSymptoms,
      'trimesterConsiderations': 'Continue with regular prenatal care',
      'whenToSeekHelp':
          'Contact your healthcare provider if you have concerns about your symptoms',
    };
  }

  static Future<Map<String, dynamic>> getPregnancyAdvice({
    required String question,
    String? pregnancyWeek,
    String? trimester,
  }) async {
    try {
      String prompt = 'Pregnancy question: $question';
      if (pregnancyWeek != null) {
        prompt += ' (Week $pregnancyWeek';
        if (trimester != null) {
          prompt += ', $trimester trimester';
        }
        prompt += ')';
      }
      prompt += '. Provide helpful, evidence-based advice.';

      final response = await http.post(
        Uri.parse('$_baseUrl/$_model'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'inputs': prompt,
          'parameters': {
            'max_length': 300,
            'temperature': 0.8,
            'do_sample': true,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        String answer = '';

        if (data is List && data.isNotEmpty) {
          if (data[0] is Map && data[0].containsKey('generated_text')) {
            answer = data[0]['generated_text'];
          } else if (data[0] is String) {
            answer = data[0];
          }
        } else if (data is Map && data.containsKey('generated_text')) {
          answer = data['generated_text'];
        } else if (data is String) {
          answer = data;
        }

        return {
          'answer': answer.isNotEmpty
              ? answer
              : 'I recommend consulting with your healthcare provider for personalized advice.',
          'source': 'Hugging Face AI',
        };
      } else {
        return _fallbackPregnancyAdvice(question, pregnancyWeek, trimester);
      }
    } catch (e) {
      return _fallbackPregnancyAdvice(question, pregnancyWeek, trimester);
    }
  }

  static Map<String, dynamic> _fallbackPregnancyAdvice(
      String question, String? pregnancyWeek, String? trimester) {
    return {
      'answer':
          'For personalized pregnancy advice, I recommend consulting with your healthcare provider. They can provide evidence-based guidance tailored to your specific situation and pregnancy stage.',
      'source': 'Local Advice',
    };
  }
}
