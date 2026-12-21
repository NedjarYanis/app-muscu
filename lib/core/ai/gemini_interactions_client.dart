import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../security/byok_key_storage.dart';

/// Thrown when the user triggers a Gemini AI feature without a saved BYOK key.
class MissingByokKeyException implements Exception {
  const MissingByokKeyException([
    this.message = 'Ajoute ta clé API Gemini gratuite dans Profil pour utiliser cette fonctionnalité.',
  ]);

  final String message;

  @override
  String toString() => message;
}

/// Thrown when the Gemini Interactions API v1 returns an error or invalid output.
class GeminiApiException implements Exception {
  const GeminiApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Shared BYOK HTTP client for the Gemini Interactions API v1.
///
/// Guarantees:
/// - Zero hardcoded API keys (reads strictly from [ByokKeyStorage]).
/// - Stateless calls (`store: false`).
/// - Unified error mapping for 401/403/429/network failures.
/// - Clean `dispose()` closing only owned HTTP clients.
class GeminiInteractionsClient {
  GeminiInteractionsClient({required this._keyStorage, http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  /// Verified balanced multimodal model from `gemini-api-dev`.
  static const String defaultModel = 'gemini-4-hydrogen';

  static final Uri interactionsEndpoint = Uri.parse(
    'https://generativelanguage.googleapis.com/v1/interactions',
  );

  final ByokKeyStorage _keyStorage;
  final http.Client _client;
  final bool _ownsClient;

  Future<bool> hasApiKey() => _keyStorage.hasGeminiKey();

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }

  /// Sends a single stateless Interactions API v1 request and returns the
  /// raw decoded response map.
  Future<Map<String, dynamic>> createInteractionRaw({
    required String systemInstruction,
    required List<Map<String, Object?>> input,
    Map<String, Object?>? responseSchema,
    List<Map<String, Object?>>? tools,
    String model = defaultModel,
    Duration timeout = const Duration(seconds: 25),
  }) async {
    final apiKey = await _keyStorage.readGeminiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw const MissingByokKeyException();
    }

    final payload = <String, Object?>{
      'model': model,
      'store': false,
      'system_instruction': systemInstruction,
      'input': input,
      if (tools != null && tools.isNotEmpty) 'tools': tools,
      if (responseSchema != null)
        'response_format': {
          'type': 'text',
          'mime_type': 'application/json',
          'schema': responseSchema,
        },
    };

    http.Response response;
    try {
      response = await _client
          .post(
            interactionsEndpoint,
            headers: {
              'x-goog-api-key': apiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(timeout);
    } catch (_) {
      throw const GeminiApiException(
        'Connexion à Gemini impossible. Vérifie ton réseau.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw GeminiApiException(
          'Clé API Gemini invalide ou refusée. Vérifie-la dans Profil.',
          statusCode: response.statusCode,
        );
      }
      if (response.statusCode == 429) {
        throw GeminiApiException(
          'Quota gratuit Gemini temporairement atteint. Réessaie dans un instant.',
          statusCode: response.statusCode,
        );
      }
      throw GeminiApiException(
        'Erreur Gemini (${response.statusCode}). Réessaie.',
        statusCode: response.statusCode,
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw const GeminiApiException('Réponse Gemini illisible.');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const GeminiApiException('Réponse Gemini inattendue.');
    }
    return decoded;
  }

  /// Sends a stateless request and returns the concatenated trailing text output.
  Future<String> createInteraction({
    required String systemInstruction,
    required List<Map<String, Object?>> input,
    Map<String, Object?>? responseSchema,
    List<Map<String, Object?>>? tools,
    String model = defaultModel,
    Duration timeout = const Duration(seconds: 25),
  }) async {
    final decoded = await createInteractionRaw(
      systemInstruction: systemInstruction,
      input: input,
      responseSchema: responseSchema,
      tools: tools,
      model: model,
      timeout: timeout,
    );

    final text = extractOutputText(decoded);
    if (text == null || text.trim().isEmpty) {
      throw const GeminiApiException('Réponse Gemini vide.');
    }
    return text.trim();
  }

  /// Extracts concatenated text from trailing `model_output` steps in
  /// Gemini Interactions API v1 responses.
  static String? extractOutputText(Map<String, dynamic> interactionJson) {
    final steps = interactionJson['steps'];
    if (steps is! List || steps.isEmpty) return null;

    final buffer = StringBuffer();
    for (var i = steps.length - 1; i >= 0; i--) {
      final step = steps[i];
      if (step is! Map) continue;
      if (step['type'] != 'model_output') {
        if (buffer.isNotEmpty) break;
        continue;
      }
      final content = step['content'];
      if (content is! List) continue;
      final stepBuffer = StringBuffer();
      for (final item in content) {
        if (item is Map && item['type'] == 'text' && item['text'] is String) {
          stepBuffer.write(item['text'] as String);
        }
      }
      if (stepBuffer.isNotEmpty) {
        final combined = stepBuffer.toString() + buffer.toString();
        buffer
          ..clear()
          ..write(combined);
      }
    }

    final result = buffer.toString().trim();
    return result.isEmpty ? null : result;
  }

  /// Extracts `function_call` items emitted in Interactions API v1 responses.
  static List<Map<String, dynamic>> extractFunctionCalls(
    Map<String, dynamic> interactionJson,
  ) {
    final steps = interactionJson['steps'];
    if (steps is! List || steps.isEmpty) return const [];

    final calls = <Map<String, dynamic>>[];
    for (final step in steps) {
      if (step is! Map) continue;
      final content = step['content'];
      if (content is! List) continue;
      for (final item in content) {
        if (item is Map && item['type'] == 'function_call') {
          calls.add(item.map((k, v) => MapEntry(k.toString(), v)));
        }
      }
    }
    return calls;
  }
}

final geminiInteractionsClientProvider = Provider<GeminiInteractionsClient>((
  ref,
) {
  final client = GeminiInteractionsClient(
    keyStorage: ref.watch(byokKeyStorageProvider),
  );
  ref.onDispose(client.dispose);
  return client;
});
