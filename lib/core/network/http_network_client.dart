import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

import '../logging/debug_logger.dart';
import 'network_client.dart';
import 'network_exception.dart';

@LazySingleton(as: NetworkClient)
class HttpNetworkClient with DebugLogger implements NetworkClient {
  const HttpNetworkClient(this._client);

  final http.Client _client;

  @override
  String get logTag => 'NetworkClient';

  @override
  Future<Map<String, dynamic>> getJson(Uri url) async {
    try {
      debugLog('GET $url');
      final response = await _client.get(
        url,
        headers: const {'Accept': 'application/json'},
      );
      debugLog('Response ${response.statusCode} $url\n${response.body}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw NetworkException(
          statusCode: response.statusCode,
          message: 'The API returned HTTP ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw const NetworkException(
          message: 'The API returned an unsupported response format.',
        );
      }
      return Map<String, dynamic>.from(decoded);
    } on NetworkException {
      rethrow;
    } on FormatException catch (error) {
      debugLog('Invalid JSON from $url: $error');
      throw const NetworkException(message: 'The API returned invalid JSON.');
    } catch (error) {
      debugLog('Request failed for $url: $error');
      throw const NetworkException(
        message: 'Could not reach the API. Check the server and base URL.',
      );
    }
  }
}
