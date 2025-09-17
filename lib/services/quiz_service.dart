// lib/services/quiz_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class QuizService {
  String baseUrl = "http://192.168.18.49:8000";//http://10.0.2.2:8000
  // /// Detect environment and return correct backend URL
  // String get baseUrl {
  //   if (Platform.isAndroid) {
  //     // 🔹 Android Emulator
  //     return "http://192.168.18.49:8000";//http://10.0.2.2:8000
  //   }
  //
  //   if (Platform.isIOS) {
  //     // 🔹 iOS Simulator
  //     return "http://127.0.0.1:8000";
  //   }
  //
  //   // 🔹 Physical Device (Android/iOS over USB/Wi-Fi)
  //   // Replace with your PC's LAN IP (from ipconfig/ifconfig)
  //   return "http://192.168.18.49:8000"; // ✅ Added missing :8000
  // }

  /// 🔹 Generate quiz from backend
  Future<bool> generateQuiz({
    required String fileId,
    required String driveFileId,
    required String type,
    required String userId,
    int nQuestions = 5,
  }) async {
    final url = Uri.parse("$baseUrl/generate-quiz");
    print("🌐 Calling backend at: $url");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "fileId": fileId,
          "driveFileId": driveFileId,
          "type": type,
          "userId": userId,
          "n_questions": nQuestions,
        }),
      );

      if (response.statusCode == 200) {
        print("✅ Quiz generated successfully for $fileId");
        return true;
      } else {
        print("❌ Quiz generation failed: ${response.statusCode} ${response.body}");
        return false;
      }
    } catch (e) {
      print("⚠️ Error calling backend: $e");
      return false;
    }
  }
}
