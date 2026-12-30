import 'dart:async';
import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';

import 'package:campus_events_clubs/core/config/app_config.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/events/domain/ai_summary_service.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';

/// Function that sends a prompt to an AI model and returns raw response text.
///
/// Injected in tests so unit tests never call the real Gemini API.
typedef AiTextGenerator = Future<String> Function(String prompt);

/// Gemini implementation of [AiSummaryService].
///
/// Reads the API key from [AppConfig] (`--dart-define=GEMINI_API_KEY=...`)
/// and never hardcodes secrets in source code.
class GeminiAiSummaryService implements AiSummaryService {
  GeminiAiSummaryService({
    required this._apiKey,
    this.modelName = defaultModelName,
    this.timeout = const Duration(seconds: 15),
    this._textGenerator,
  });

  factory GeminiAiSummaryService.fromConfig(
    AppConfig config, {
    Duration timeout = const Duration(seconds: 15),
  }) {
    return GeminiAiSummaryService(
      apiKey: config.geminiApiKey,
      timeout: timeout,
    );
  }

  static const String defaultModelName = 'gemini-1.5-flash';

  static const String defaultDisclaimer =
      'AI-generated summary — verify dates, venue, and requirements against '
      'the original event description above.';

  final String _apiKey;
  final String modelName;
  final Duration timeout;
  final AiTextGenerator? _textGenerator;

  @override
  Future<AiSummaryResult> summarizeEvent({
    required Event event,
    required List<String> userInterests,
  }) async {
    if (_textGenerator == null && _apiKey.trim().isEmpty) {
      throw const NetworkException(
        'Gemini API key is not configured. Run the app with '
        '--dart-define=GEMINI_API_KEY=<your-key>.',
      );
    }

    final String prompt = buildPrompt(
      event: event,
      userInterests: userInterests,
    );

    final String rawResponse = await _generateText(prompt);
    return parseResponse(rawResponse);
  }

  /// Builds a privacy-preserving prompt containing only event metadata and
  /// non-PII topical interest tags.
  static String buildPrompt({
    required Event event,
    required List<String> userInterests,
  }) {
    final String interestsText = userInterests.isEmpty
        ? 'none specified'
        : userInterests.join(', ');

    return '''
Summarize the following university campus event using only the supplied details.
Do not invent dates, rooms, prices, or speaker credentials.
Return strictly valid JSON with this shape:
{"takeaways": ["...", "...", "..."], "relevanceTags": ["...", "..."]}

Rules:
- Provide 3 concise bullet takeaways in "takeaways".
- Provide 2 to 5 short topical tags in "relevanceTags".
- Output JSON only, with no markdown fences or extra commentary.

Event title: ${event.title}
Category: ${event.category.name}
Description: ${event.description}
Agenda: ${event.agenda}
User topical interests: $interestsText
''';
  }

  /// Parses raw JSON text from Gemini into a validated [AiSummaryResult].
  static AiSummaryResult parseResponse(String rawResponse) {
    final String cleaned = _stripCodeFences(rawResponse.trim());
    if (cleaned.isEmpty) {
      throw const NetworkException(
        'The AI service returned an empty summary. Please try again.',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(cleaned);
    } on FormatException catch (error) {
      throw NetworkException(
        'The AI service returned an unexpected response format.',
        cause: error,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const NetworkException(
        'The AI service returned an invalid summary structure.',
      );
    }

    final List<String> takeaways = _readStringList(decoded, 'takeaways');
    final List<String> relevanceTags =
        _readStringList(decoded, 'relevanceTags');

    if (takeaways.isEmpty) {
      throw const NetworkException(
        'The AI service did not return any takeaways. Please try again.',
      );
    }

    return AiSummaryResult(
      takeaways: takeaways,
      relevanceTags: relevanceTags,
      disclaimer: defaultDisclaimer,
    );
  }

  Future<String> _generateText(String prompt) async {
    try {
      final Future<String> request = _textGenerator != null
          ? _textGenerator(prompt)
          : _callGemini(prompt);
      return await request.timeout(timeout);
    } on TimeoutException catch (error) {
      throw NetworkException(
        'The AI summary took too long to respond. Please try again.',
        cause: error,
      );
    } on GenerativeAIException catch (error) {
      throw NetworkException(
        'Could not generate an AI summary right now.',
        cause: error,
      );
    } on AppException {
      rethrow;
    } catch (error) {
      throw NetworkException(
        'Something went wrong while contacting the AI service.',
        cause: error,
      );
    }
  }

  Future<String> _callGemini(String prompt) async {
    final GenerativeModel model = GenerativeModel(
      model: modelName,
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
      ),
    );
    final GenerateContentResponse response = await model.generateContent(
      <Content>[Content.text(prompt)],
    );
    return response.text ?? '';
  }

  static String _stripCodeFences(String text) {
    if (text.startsWith('```') && text.endsWith('```')) {
      final List<String> lines = text.split('\n');
      if (lines.length >= 3) {
        return lines.sublist(1, lines.length - 1).join('\n').trim();
      }
    }
    return text;
  }

  static List<String> _readStringList(
    Map<String, dynamic> json,
    String key,
  ) {
    final Object? value = json[key];
    if (value is! List<dynamic>) {
      throw NetworkException(
        'The AI service response was missing "$key".',
      );
    }
    final List<String> items = <String>[];
    for (final Object? entry in value) {
      if (entry is String && entry.trim().isNotEmpty) {
        items.add(entry.trim());
      }
    }
    return items;
  }
}
