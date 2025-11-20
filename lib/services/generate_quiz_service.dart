//uvicorn app:app --host 0.0.0.0 --port 8000
// lib/services/generate_quiz_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

class GenerateQuizService {
  // Use 10.0.2.2 for Android Emulator, or your local IP for physical device.
  static const String _baseUrl = 'http://10.0.2.2:8000';

  Future<String> generateQuiz({
    required String materialId,
    required String uploaderId,
  }) async {
    final url = Uri.parse('$_baseUrl/generate-quiz');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'materialId': materialId,
          'uploaderId': uploaderId,
        }),
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        if (body['ok'] == true && body['quizId'] != null) {
          return body['quizId']; // Returns the new quiz ID
        }
        throw Exception(body['detail'] ?? 'Quiz generation failed on the server.');
      } else {
        final errorBody = json.decode(response.body);
        throw Exception('Server Error ${response.statusCode}: ${errorBody['detail'] ?? response.reasonPhrase}');
      }
    } catch (e) {
      throw Exception('Failed to connect to AI server. Check network or FastAPI status. Error: ${e.toString()}');
    }
  }
}