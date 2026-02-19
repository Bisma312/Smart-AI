import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String apiKey = "AIzaSyB9Fc_nslqben-Iw3sAS-iiuGZnriMILBQ";
  final String baseUrl = "https://generativelanguage.googleapis.com/v1/models";

  Future<String> sendMessage(String prompt) async {
    // Use a model that your key supports
    final url = Uri.parse("$baseUrl/gemini-2.5-flash:generateContent?key=$apiKey");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "contents": [
          {
            "parts": [{"text": prompt}]
          }
        ]
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["candidates"][0]["content"]["parts"][0]["text"];
    } else {
      throw Exception("Failed: ${response.statusCode} - ${response.body}");
    }
  }
}
