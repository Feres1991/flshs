import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:my_school/services/app_storage.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/api_response.dart';
import 'package:my_school/utils/strings.dart';

class ApiService {
  final http.Client _client = http.Client();
  bool _isRefreshing = false;
  Completer<void>? _refreshCompleter;

  static Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Accept-Language': Get.locale?.languageCode ?? 'fr',
  };

  /// Detect File(s) inside the body map
  bool _bodyHasFiles(Object? value) {
    return switch (value) {
      File() || XFile() || Uint8List() || List<int>() => true, // Direct uploadable / file-like types

      Map m => m.values.any(_bodyHasFiles), // Values can be anything; check them all.
      Iterable it => it.any(_bodyHasFiles), // Handles List, Set, etc.

      _ => false,
    };
  }

  /// 🔧 Helper to send requests
  Future<http.Response> _send(Uri url, String method, Map<String, String> headers, Map<String, dynamic>? body) {
    if (body != null && _bodyHasFiles(body)) return _sendMultipart(url, method, headers, body); // check body if it has file then return _sendMultipart

    return switch (method.toUpperCase()) {
      'GET' => _client.get(url, headers: headers),
      'POST' => _client.post(url, headers: headers, body: jsonEncode(body)),
      'PUT' => _client.put(url, headers: headers, body: jsonEncode(body)),
      'DELETE' => _client.delete(url, headers: headers),
      _ => throw UnsupportedError('Unsupported HTTP method: $method'),
    };
  }

  Future<http.Response> _sendMultipart(Uri url, String method, Map<String, String> headers, Map<String, dynamic> body) async {
    if (method.toUpperCase() != 'POST' && method.toUpperCase() != 'PUT') {
      throw ApiError("Multipart supports only POST or PUT", code: 405);
    }

    headers.remove('Content-Type'); // Remove Content-Type to avoid conflicts

    final request = http.MultipartRequest(method, url)..headers.addAll(headers); // Create MultipartRequest and add headers (except Content-Type)

    for (final entry in body.entries) {
      final key = entry.key;
      final value = entry.value;

      if (value is File) {
        request.files.add(await http.MultipartFile.fromPath(key, value.path));
      } else {
        request.fields[key] = value.toString();
      }
    }

    final streamed = await request.send();

    return await http.Response.fromStream(streamed);
  }

  /// 🔓 Public request (no token)
  Future<ApiResponse> publicRequest(String urlString, {String method = 'GET', Map<String, String>? headers, Map<String, dynamic>? body}) async {
    return await request(urlString, method: method, headers: headers, body: body, authenticated: false);
  }

  /// 🔐 Authenticated & General request handler
  Future<ApiResponse> request(
    String urlString, {
    String method = 'GET',
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    bool authenticated = true,
    bool retry = true,
  }) async {
    Uri url = Uri.parse(urlString);

    try {
      // 🔐 Add headers
      final requestHeaders = {
        ...defaultHeaders,
        if (headers != null) ...headers,
      };

      // 🔐 Authenticated route? Add token if available
      String? token;
      if (authenticated) {
        token = await AppStorage.getAccessToken();

        // Ne pas bloquer si le token n'existe pas lors d'une première connexion
        if (token != null) {
          requestHeaders['Authorization'] = 'Bearer $token';
        }
      }

      if (kDebugMode) {
        debugPrint("🌐 API Request: $method $urlString");
        debugPrint("📦 Body: $body");
        debugPrint("🔐 Authenticated: $authenticated");
        debugPrint("🔑 Headers: $requestHeaders");
      }

      if (kDebugMode) debugPrint("📤 Envoi de la requête...");
      final http.Response response = await _send(url, method, requestHeaders, body); // Send request
      if (kDebugMode) debugPrint("✅ Requête envoyée avec succès");

      if (kDebugMode) {
        debugPrint("📥 Response Status: ${response.statusCode}");
        debugPrint("📥 Response Body: ${response.body}");
        debugPrint("📥 Response Headers: ${response.headers}");
      }

      // Handle 401: token expired
      if (response.statusCode == 401 && authenticated && retry) {
        if (kDebugMode) debugPrint("🔄 Code 401 détecté, tentative de refresh...");
        return await _handle401AndRetry(urlString, method, headers, body);
      }

      if (kDebugMode) debugPrint("🔍 Début du parsing JSON...");
      final result = jsonDecode(response.body); // 🧠 Parse JSON
      if (kDebugMode) debugPrint("✅ JSON parsé avec succès");

      if (kDebugMode) debugPrint("📊 Parsed Result: $result");

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Gérer le format de réponse spécifique de l'API Backend
        if (result['status'] != null && result['errNum'] != null) {
          // Format: {"status": 200, "errNum": "200", "msg": "ok", ...}
          final isSuccess = result['status'] == 200 && result['errNum'] == '200';
          return ApiResponse.fromJson({
            'success': isSuccess,
            'message': result['msg'] ?? (isSuccess ? 'Success' : 'Error'),
            'data': result,
          });
        }

        return ApiResponse.fromJson(result); // return a success response
      }

      throw ApiError(result['message'] ?? result['msg'] ?? 'Request failed', code: response.statusCode, errors: result['errors'] ?? {});
    } on ApiError {
      if (kDebugMode) debugPrint("❌ ApiError capturée, on la relance");
      rethrow;
    } on SocketException catch (e) {
      if (kDebugMode) debugPrint("❌ SocketException: $e");
      throw ApiError("No internet connection", code: 503);
    } on http.ClientException catch (e) {
      if (kDebugMode) debugPrint("❌ ClientException: ${e.message}");
      throw ApiError("HTTP client error: ${e.message}", code: 500);
    } on FormatException catch (e, stackTrace) {
      if (kDebugMode) {
        debugPrint("❌ FormatException lors du parsing JSON: ${e.message}");
        debugPrint("📍 StackTrace: $stackTrace");
      }
      throw ApiError("Invalid response format: ${e.message}", code: 500);
    } catch (e, stackTrace) {
      if (kDebugMode) {
        debugPrint("❌ Exception inattendue: $e");
        debugPrint("❌ Type: ${e.runtimeType}");
        debugPrint("📍 StackTrace: $stackTrace");
      }
      throw ApiError("${AppText.somethingWentWrong} - Details: $e", code: 500);
    }
  }

  /// Handles 401 Unauthorized responses with token refresh
  Future<ApiResponse> _handle401AndRetry(String urlString, String method, Map<String, String>? headers, Map<String, dynamic>? body) async {
    // If already refreshing: wait for it
    if (_isRefreshing) {
      if (kDebugMode) debugPrint('⏳ Waiting for refresh to finish...');

      await _refreshCompleter!.future;

      if (kDebugMode) debugPrint('✅ Unblocked! Retrying API request...');

      return await request(urlString, method: method, headers: headers, body: body, retry: false);
    }

    // Start refresh
    _isRefreshing = true;
    _refreshCompleter = Completer<void>();

    if (kDebugMode) debugPrint('🔄 Starting token refresh...');

    try {
      final refreshResponse = await request(EndPoints.refreshToken, method: 'POST');
      await AppStorage.saveAccessToken(refreshResponse.data['access_token']);

      _refreshCompleter?.complete(); // Notify all waiters

      if (kDebugMode) debugPrint('🌐 Refreshed! Retrying original request...');

      return await request(urlString, method: method, headers: headers, body: body, retry: false);
    } catch (e) {
      _refreshCompleter?.completeError(e);

      if (kDebugMode) debugPrint('❌ Refresh failed: $e');

      throw ApiError("Unauthorized after retry", code: 401);
    } finally {
      _isRefreshing = false;
      _refreshCompleter = null;
    }
  }

  /// 📅 Get academic years list
  Future<ApiResponse> getAnneeUniversitaire() async {
    try {
      return await request(
        EndPoints.anneUniversitaire,
        method: 'GET',
      );
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error fetching academic years: $e');
      rethrow;
    }
  }
}
