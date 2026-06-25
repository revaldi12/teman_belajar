import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Flutter Web di laptop: gunakan localhost.
  // HP Android nyata: ganti localhost dengan IP laptop.
  static const String baseUrl = 'http://localhost/teman_belajar_api';

  static Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> get(String endpoint) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    final response = await http.get(url);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
