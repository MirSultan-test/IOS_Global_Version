import 'dart:convert';
import '../env.dart';
import 'package:http/http.dart' as http;
import '../exceptions/server_exceptions.dart';

class DHttpServices {
  static String _getBaseUrl(String? type) {
    return (type != null && type.toLowerCase() == 'p') ? Env.pBaseUrl : Env.zBaseUrl;
  }

  // Helper method to make a GET request
  static Future<http.Response> get({String? type, required String endpoint}) async {
    final response = await http.get(Uri.parse('${_getBaseUrl(type)}/$endpoint'));
    return response;
  }

  // Helper method to make a POST request
  static Future<Map<String, dynamic>> post({String? type, required String endpoint, dynamic data}) async {
    final response = await http.post(
      Uri.parse('${_getBaseUrl(type)}/$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    return _handleResponse(response);
  }

  // Helper method to make a PUT request
  static Future<Map<String, dynamic>> put({String? type, required String endpoint, dynamic data}) async {
    final response = await http.put(
      Uri.parse('${_getBaseUrl(type)}/$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    return _handleResponse(response);
  }

  // Helper method to make a DELETE request
  static Future<http.Response> delete({String? type, required String endpoint}) async {
    final response = await http.delete(Uri.parse('${_getBaseUrl(type)}/$endpoint'));
    return response;
  }

  // Handle the HTTP response
  static Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      ServerExceptionHandler.handleError(response);
      throw Exception("HTTP Error: ${response.statusCode}");
    }
  }
}
