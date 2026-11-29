import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String get geminiApiKey => dotenv.env['GEMINI_API_KEY'] ?? '';
  // WHY: Model names are retired over time; check the Gemini API model list. Default model is 'gemini-3.5-flash'.
  static String get geminiModel => dotenv.env['GEMINI_MODEL'] ?? 'gemini-3.5-flash';
  static String get geminiModelFallback => dotenv.env['GEMINI_MODEL_FALLBACK'] ?? 'gemini-3.1-flash-lite';
  static String get geminiBaseUrl => dotenv.env['GEMINI_BASE_URL'] ?? 'https://generativelanguage.googleapis.com/v1beta';
  static int get geminiTimeoutSeconds => int.tryParse(dotenv.env['GEMINI_TIMEOUT_SECONDS'] ?? '8') ?? 8;
  static double get llmFallbackThreshold => double.tryParse(dotenv.env['LLM_FALLBACK_THRESHOLD'] ?? '0.70') ?? 0.70;
  static int get assistantTimeoutSeconds => int.tryParse(dotenv.env['ASSISTANT_TIMEOUT_SECONDS'] ?? '20') ?? 20;
  static int get assistantMaxToolCalls => int.tryParse(dotenv.env['ASSISTANT_MAX_TOOL_CALLS'] ?? '3') ?? 3;
}
