import 'dart:convert';
import 'package:http/http.dart' as http;

class SummaryService {
  // Use your Render deployed URL
  static const String backendBaseUrl = "https://summarization-backend-2q6c.onrender.com";

  // Summarize text
  static Future<String> summarizeText(String text) async {
    final url = Uri.parse("$backendBaseUrl/summarize");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"text": text}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["summary"] ?? "No summary generated";
    } else {
      throw Exception("Failed to summarize: ${response.body}");
    }
  }
}
