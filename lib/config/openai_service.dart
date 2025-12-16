import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'ai_secrets.dart';

class OpenAIService {
  OpenAIService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Envía un mensaje del usuario y devuelve la respuesta de la IA como texto plano.
  ///
  /// Implementación mínima usando la API Chat Completions (estilo OpenAI).
  Future<String> sendMessage(String userMessage) async {
    if (aiApiKey.isEmpty) {
      throw StateError(
        'AI_API_KEY no está configurado. Ejecuta con --dart-define=AI_API_KEY=tu_key',
      );
    }

    final uri = Uri.parse('$aiBaseUrl/chat/completions');

    // Construimos mensajes: sistema + usuario actual
    final body = jsonEncode({
      'model': aiModel,
      'temperature': 0.7,
      'messages': [
        {'role': 'system', 'content': aiSystemPrompt},
        {'role': 'user', 'content': userMessage},
      ],
    });

    try {
      final resp = await _client
          .post(
            uri,
            headers: {
              HttpHeaders.authorizationHeader: 'Bearer $aiApiKey',
              HttpHeaders.contentTypeHeader: 'application/json',
              HttpHeaders.acceptHeader: 'application/json',
            },
            body: body,
          )
          .timeout(const Duration(seconds: 45));

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final choices = data['choices'] as List<dynamic>?;
        final msg = choices != null && choices.isNotEmpty
            ? choices.first['message'] as Map<String, dynamic>?
            : null;
        final content = msg != null ? (msg['content'] as String? ?? '') : '';
        if (content.trim().isEmpty) {
          throw StateError('La IA respondió vacío.');
        }
        return content.trim();
      } else {
        final serverMsg = _extractServerError(resp.body);
        debugPrint('OpenAI error ${resp.statusCode}: $serverMsg');
        throw HttpException('Error ${resp.statusCode} al conectar con IA${serverMsg.isNotEmpty ? ': $serverMsg' : ''}');
      }
    } on SocketException catch (e) {
      debugPrint('SocketException: $e');
      rethrow;
    } on HttpException catch (e) {
      debugPrint('HttpException: $e');
      rethrow;
    } on FormatException catch (e) {
      debugPrint('FormatException parseando respuesta: $e');
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('Timeout: $e');
      rethrow;
    }
  }

  String _extractServerError(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        if (decoded['error'] is Map<String, dynamic>) {
          final err = decoded['error'] as Map<String, dynamic>;
          final msg = (err['message'] as String?) ?? '';
          final code = err['code']?.toString() ?? '';
          return [msg, code].where((s) => s.isNotEmpty).join(' | ');
        }
        if (decoded['message'] is String) {
          return decoded['message'] as String;
        }
      }
    } catch (_) {
      // ignorar errores de parseo
    }
    return body.length <= 300 ? body : body.substring(0, 300);
  }

  void dispose() {
    _client.close();
  }
}
