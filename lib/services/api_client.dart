import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/project.dart';
import '../models/experience.dart';

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'HTTP $statusCode: $message';
}

class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Uri _uri(String path) => Uri.parse(baseUrl).resolve(path);

  Map<String, String> _headers({String? token, bool json = false}) => {
    'Accept': 'application/json',
    if (json) 'Content-Type': 'application/json; charset=UTF-8',
    if (token != null) 'Authorization': 'Token $token',
  };

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw ApiException(
      response.statusCode,
      utf8.decode(response.bodyBytes, allowMalformed: true),
    );
  }

  dynamic _decode(http.Response response) =>
      jsonDecode(utf8.decode(response.bodyBytes));

  Future<List<Project>> getProjects() async {
    final response = await _client.get(
      _uri('/api/v1/projects/'),
      headers: _headers(),
    );
    _ensureSuccess(response);

    final items = _decode(response) as List<dynamic>;
    return items
        .map((item) => Project.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Project> createProject(
    Project project, {
    required String token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/projects/'),
      headers: _headers(token: token, json: true),
      body: jsonEncode(project.toJson()),
    );
    _ensureSuccess(response);

    if (response.statusCode != 201) {
      throw ApiException(
        response.statusCode,
        'Respons pembuatan proyek tidak sesuai.',
      );
    }
    return Project.fromJson(_decode(response) as Map<String, dynamic>);
  }

  Future<List<Experience>> getExperiences() async {
    final response = await _client.get(
      _uri('/api/v1/experience/'),
      headers: _headers(),
    );
    _ensureSuccess(response);

    final items = _decode(response) as List<dynamic>;
    return items
        .map((item) => Experience.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Experience> createExperience(
    Experience experience, {
    required String token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/experience/'),
      headers: _headers(token: token, json: true),
      body: jsonEncode(experience.toJson()),
    );
    _ensureSuccess(response);

    if (response.statusCode != 201) {
      throw ApiException(
        response.statusCode,
        'Respons pembuatan pengalaman tidak sesuai.',
      );
    }

    return Experience.fromJson(_decode(response) as Map<String, dynamic>);
  }

  Future<String> obtainToken(String username, String password) async {
    final response = await _client.post(
      _uri('/api/v1/auth/token/'),
      headers: _headers(json: true),
      body: jsonEncode({'username': username, 'password': password}),
    );
    _ensureSuccess(response);

    final data = _decode(response) as Map<String, dynamic>;
    final token = data['token'];
    if (token is! String || token.isEmpty) {
      throw const FormatException('Respons login tidak berisi token.');
    }
    return token;
  }

  Future<void> logout({required String token}) async {
    final response = await _client.post(
      _uri('/api/v1/auth/logout/'),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);
  }

  void close() => _client.close();
}
