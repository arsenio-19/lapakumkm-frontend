import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client})
      : _client = client ?? http.Client();

  Uri _buildUri(String endpoint) {
    return Uri.parse('${ApiConfig.baseUrl}$endpoint');
  }

  Future<Map<String, String>> _getHeaders({
    bool multipart = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
    };

    if (!multipart) {
      headers['Content-Type'] = 'application/json';
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  dynamic _handleResponse(http.Response response) {
    dynamic body;

    if (response.body.isNotEmpty) {
      try {
        body = jsonDecode(response.body);
      } catch (_) {
        body = null;
      }
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return body;
    }

    String message = 'Terjadi kesalahan pada server';

    if (body is Map) {
      message = body['message']?.toString() ??
          body['error']?.toString() ??
          message;
    } else if (response.body.isNotEmpty && body == null) {
      message = 'Respons server tidak valid.';
    }

    throw Exception(message);
  }

  // Menentukan MIME type berdasarkan nama file.
  MediaType _getImageContentType(String? fileName) {
    final extension = fileName?.split('.').last.toLowerCase();

    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');

      case 'png':
        return MediaType('image', 'png');

      case 'webp':
        return MediaType('image', 'webp');

      default:
        throw Exception(
          'Format gambar harus JPG, PNG, atau WEBP.',
        );
    }
  }

  // GET
  Future<dynamic> get(String endpoint) async {
    final response = await _client.get(
      _buildUri(endpoint),
      headers: await _getHeaders(),
    );

    return _handleResponse(response);
  }

  // POST
  Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await _client.post(
      _buildUri(endpoint),
      headers: await _getHeaders(),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // PUT
  Future<dynamic> put(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await _client.put(
      _buildUri(endpoint),
      headers: await _getHeaders(),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // PATCH
  Future<dynamic> patch(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await _client.patch(
      _buildUri(endpoint),
      headers: await _getHeaders(),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // DELETE
  Future<dynamic> delete(String endpoint) async {
    final response = await _client.delete(
      _buildUri(endpoint),
      headers: await _getHeaders(),
    );

    return _handleResponse(response);
  }

  // Upload multipart untuk POST
  Future<dynamic> postMultipart(
    String endpoint, {
    required Map<String, String> fields,
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
    String fileFieldName = 'image',
  }) async {
    final request = http.MultipartRequest(
      'POST',
      _buildUri(endpoint),
    );

    request.headers.addAll(
      await _getHeaders(multipart: true),
    );

    request.fields.addAll(fields);

    if (fileBytes != null) {
      final name = fileName ?? 'image.jpg';

      request.files.add(
        http.MultipartFile.fromBytes(
          fileFieldName,
          fileBytes,
          filename: name,
          contentType: _getImageContentType(name),
        ),
      );
    } else if (filePath != null && filePath.isNotEmpty) {
      final name = fileName ?? filePath.split(RegExp(r'[/\\]')).last;

      request.files.add(
        await http.MultipartFile.fromPath(
          fileFieldName,
          filePath,
          filename: name,
          contentType: _getImageContentType(name),
        ),
      );
    }

    final streamedResponse = await _client.send(request);

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    return _handleResponse(response);
  }

  // Upload multipart untuk PUT
  Future<dynamic> putMultipart(
    String endpoint, {
    required Map<String, String> fields,
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
    String fileFieldName = 'image',
  }) async {
    final request = http.MultipartRequest(
      'PUT',
      _buildUri(endpoint),
    );

    request.headers.addAll(
      await _getHeaders(multipart: true),
    );

    request.fields.addAll(fields);

    if (fileBytes != null) {
      final name = fileName ?? 'image.jpg';

      request.files.add(
        http.MultipartFile.fromBytes(
          fileFieldName,
          fileBytes,
          filename: name,
          contentType: _getImageContentType(name),
        ),
      );
    } else if (filePath != null && filePath.isNotEmpty) {
      final name = fileName ?? filePath.split(RegExp(r'[/\\]')).last;

      request.files.add(
        await http.MultipartFile.fromPath(
          fileFieldName,
          filePath,
          filename: name,
          contentType: _getImageContentType(name),
        ),
      );
    }

    final streamedResponse = await _client.send(request);

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    return _handleResponse(response);
  }

  void dispose() {
    _client.close();
  }
}