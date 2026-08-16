import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Reads secrets from `assets/.env` (see `.env.example`) or `--dart-define`.
abstract final class EnvConfig {
  static String? _env(String key) {
    if (!dotenv.isInitialized) return null;
    return dotenv.env[key]?.trim();
  }

  /// OpenAI API key from `assets/.env` key `OPENAI_API_KEY`, or dart-define fallback.
  static String get openAiApiKey {
    final fromDotEnv = _env('OPENAI_API_KEY');
    if (fromDotEnv != null && fromDotEnv.isNotEmpty) return fromDotEnv;

    return const String.fromEnvironment('OPENAI_API_KEY');
  }

  static String? get openAiOrgId {
    final fromDotEnv = _env('OPENAI_ORG_ID');
    if (fromDotEnv != null && fromDotEnv.isNotEmpty) return fromDotEnv;
    const fromDefine = String.fromEnvironment('OPENAI_ORG_ID');
    return fromDefine.isEmpty ? null : fromDefine;
  }

  static bool get hasOpenAiApiKey => openAiApiKey.isNotEmpty;
}
