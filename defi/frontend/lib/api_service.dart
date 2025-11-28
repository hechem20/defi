import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
   final baseUrl = "http://127.0.0.1:5000";

  Future<int> getAIScore(List<double> history, double changePercent) async {
    final response = await http.post(
      Uri.parse("$baseUrl/score"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "history": history,
        "change_percent": changePercent,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body)["score"] ?? 0;
    } else {
      throw Exception("Erreur API: ${response.statusCode}");
    }
  }
  Future<Map<String, dynamic>> allocate(double usdt, Map<String, dynamic> cryptos) async {
    final response = await http.post(
      Uri.parse("$baseUrl/allocate"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "usdt": usdt,
        "cryptos": cryptos,
      }),
    );

    return jsonDecode(response.body);
  }
}
