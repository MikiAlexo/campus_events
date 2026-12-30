import 'package:campus_events_clubs/features/events/domain/event.dart';

/// Structured AI summary returned for a campus event.
class AiSummaryResult {
  const AiSummaryResult({
    required this.takeaways,
    required this.relevanceTags,
    required this.disclaimer,
  });

  final List<String> takeaways;
  final List<String> relevanceTags;
  final String disclaimer;
}

/// Contract for generating AI-assisted event summaries with user consent.
abstract interface class AiSummaryService {
  Future<AiSummaryResult> summarizeEvent({
    required Event event,
    required List<String> userInterests,
  });
}
