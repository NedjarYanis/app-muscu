import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure local storage for the user's Gemini API key (BYOK mode).
///
/// Guarantees ZERO API keys are hardcoded or committed to Git, keeping future
/// public SideStore / AltSource releases completely safe.
class ByokKeyStorage {
  ByokKeyStorage({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock,
            ),
          );

  static const String _geminiApiKeyName = 'byok_gemini_api_key';

  final FlutterSecureStorage _storage;

  Future<String?> readGeminiKey() async {
    try {
      final value = await _storage.read(key: _geminiApiKeyName);
      if (value == null || value.trim().isEmpty) return null;
      return value.trim();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveGeminiKey(String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      await deleteGeminiKey();
      return;
    }
    await _storage.write(key: _geminiApiKeyName, value: trimmed);
  }

  Future<void> deleteGeminiKey() async {
    await _storage.delete(key: _geminiApiKeyName);
  }

  Future<bool> hasGeminiKey() async {
    final key = await readGeminiKey();
    return key != null && key.isNotEmpty;
  }
}

final byokKeyStorageProvider = Provider<ByokKeyStorage>((ref) {
  return ByokKeyStorage();
});

final hasGeminiKeyProvider = FutureProvider<bool>((ref) async {
  return ref.watch(byokKeyStorageProvider).hasGeminiKey();
});
