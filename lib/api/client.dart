import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Your Flask backend's LAN address. localhost won't work here — the phone
/// is a separate device on the network, not the same machine as the server.
/// Find your PC's LAN IP with `ipconfig` (Windows) and make sure the phone
/// is on the same Wi-Fi network.
const String kApiBaseUrl = 'http://10.10.24.144:5000';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class ApiClient {
  Future<dynamic> _get(String path) async {
    final response = await http.get(Uri.parse('$kApiBaseUrl$path'));
    return _handle(response);
  }

  Future<dynamic> _post(String path, {Map<String, dynamic>? body}) async {
    final response = await http.post(
      Uri.parse('$kApiBaseUrl$path'),
      headers: body != null ? {'Content-Type': 'application/json'} : null,
      body: body != null ? jsonEncode(body) : null,
    );
    return _handle(response);
  }

  dynamic _handle(http.Response response) {
    final decoded = response.body.isNotEmpty ? jsonDecode(response.body) : null;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = (decoded is Map && decoded['error'] != null)
          ? decoded['error'] as String
          : 'Request failed with status ${response.statusCode}';
      throw ApiException(message);
    }
    return decoded;
  }

  Future<Map<String, dynamic>> getCurrentReading() async => await _get('/api/readings/current') as Map<String, dynamic>;

  Future<List<dynamic>> getReadingHistory({int limit = 100}) async =>
      await _get('/api/readings/history?limit=$limit') as List<dynamic>;

  Future<Map<String, dynamic>> postAdvisory() async => await _post('/api/advisory') as Map<String, dynamic>;

  Future<Map<String, dynamic>> postPlantHealth(File photo) async {
    final request = http.MultipartRequest('POST', Uri.parse('$kApiBaseUrl/api/plant-health'));
    request.files.add(await http.MultipartFile.fromPath('photo', photo.path));
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return _handle(response) as Map<String, dynamic>;
  }

  Future<List<dynamic>> getPlantHealthHistory({int limit = 10}) async =>
      await _get('/api/plant-health/history?limit=$limit') as List<dynamic>;

  Future<List<dynamic>> getActivity({int limit = 20}) async => await _get('/api/activity?limit=$limit') as List<dynamic>;

  Future<Map<String, dynamic>> postIrrigationTrigger(int durationSeconds) async =>
      await _post('/api/irrigation/trigger', body: {'duration_seconds': durationSeconds}) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getIrrigationStatus() async => await _get('/api/irrigation/status') as Map<String, dynamic>;
}
