import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_events_clubs/core/config/app_config.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/events/data/gemini_ai_summary_service.dart';
import 'package:campus_events_clubs/features/events/domain/ai_summary_service.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';

/// Provider for the active [AiSummaryService].
final aiSummaryServiceProvider = Provider<AiSummaryService>((ref) {
  return GeminiAiSummaryService.fromConfig(AppConfig.fromEnvironment());
});

/// Lifecycle states for the consented AI summary workflow.
enum AiSummaryStatus {
  awaitingConsent,
  refused,
  loading,
  success,
  error,
}

/// Immutable state shown by [AiEventSummaryScreen].
class AiSummaryState {
  const AiSummaryState({
    this.status = AiSummaryStatus.awaitingConsent,
    this.result,
    this.errorMessage,
  });

  final AiSummaryStatus status;
  final AiSummaryResult? result;
  final String? errorMessage;
}

/// Manages explicit user consent and AI summary requests.
///
/// Nothing is sent to the AI service until [consentAndSummarize] is called.
class AiSummaryController extends Notifier<AiSummaryState> {
  @override
  AiSummaryState build() {
    return const AiSummaryState();
  }

  /// Records that the user declined to send event data to the AI service.
  void declineConsent() {
    state = const AiSummaryState(status: AiSummaryStatus.refused);
  }

  /// Returns to the disclosure card so the user can review it again.
  void resetConsent() {
    state = const AiSummaryState();
  }

  /// Sends event text and non-PII topical tags to [aiSummaryServiceProvider]
  /// after explicit user consent.
  Future<void> consentAndSummarize({
    required Event event,
    required List<String> userInterests,
  }) async {
    state = const AiSummaryState(status: AiSummaryStatus.loading);
    try {
      final AiSummaryResult result = await ref
          .read(aiSummaryServiceProvider)
          .summarizeEvent(
            event: event,
            userInterests: userInterests,
          );
      if (!ref.mounted) {
        return;
      }
      state = AiSummaryState(
        status: AiSummaryStatus.success,
        result: result,
      );
    } on AppException catch (error) {
      if (!ref.mounted) {
        return;
      }
      state = AiSummaryState(
        status: AiSummaryStatus.error,
        errorMessage: error.message,
      );
    } catch (_) {
      if (!ref.mounted) {
        return;
      }
      state = const AiSummaryState(
        status: AiSummaryStatus.error,
        errorMessage: 'Could not generate a summary. Please try again.',
      );
    }
  }
}

final aiSummaryControllerProvider =
    NotifierProvider.autoDispose<AiSummaryController, AiSummaryState>(
      AiSummaryController.new,
    );
