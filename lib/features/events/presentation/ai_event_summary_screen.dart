import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/events/domain/ai_summary_service.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/presentation/ai_summary_providers.dart';
import 'package:campus_events_clubs/features/events/presentation/event_providers.dart';

/// Displays an opt-in, AI-generated summary of an event with explicit consent
/// and disclosure before sending any text to Google Gemini.
class AiEventSummaryScreen extends ConsumerWidget {
  const AiEventSummaryScreen({required this.eventId, super.key});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<EventDetails?> detailsAsync = ref.watch(
      eventDetailsProvider(eventId),
    );
    final AiSummaryState summaryState = ref.watch(aiSummaryControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('AI Event Summary')),
      body: detailsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (Object error, StackTrace _) => _CenteredMessage(
          icon: Icons.error_outline,
          iconColor: Colors.red,
          title: 'Could not load event',
          message: error is AppException
              ? error.message
              : 'Please try loading the event again.',
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(eventDetailsProvider(eventId)),
        ),
        data: (EventDetails? details) {
          if (details == null) {
            return const _CenteredMessage(
              icon: Icons.event_busy,
              iconColor: Colors.grey,
              title: 'Event not found',
              message: 'This event may have been removed or is unavailable.',
            );
          }

          final Event event = details.event;
          final List<String> topicalInterests = <String>[event.category.name];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Text(
                event.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                event.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),
              switch (summaryState.status) {
                AiSummaryStatus.awaitingConsent => _ConsentDisclosureCard(
                  onConsent: () => ref
                      .read(aiSummaryControllerProvider.notifier)
                      .consentAndSummarize(
                        event: event,
                        userInterests: topicalInterests,
                      ),
                  onDecline: () => ref
                      .read(aiSummaryControllerProvider.notifier)
                      .declineConsent(),
                ),
                AiSummaryStatus.refused => _RefusedCard(
                  onReviewDisclosure: () => ref
                      .read(aiSummaryControllerProvider.notifier)
                      .resetConsent(),
                ),
                AiSummaryStatus.loading => const _LoadingCard(),
                AiSummaryStatus.error => _ErrorCard(
                  message:
                      summaryState.errorMessage ??
                      'Could not generate a summary right now.',
                  onRetry: () => ref
                      .read(aiSummaryControllerProvider.notifier)
                      .consentAndSummarize(
                        event: event,
                        userInterests: topicalInterests,
                      ),
                  onDecline: () => ref
                      .read(aiSummaryControllerProvider.notifier)
                      .declineConsent(),
                ),
                AiSummaryStatus.success => _SummaryResultCard(
                  result: summaryState.result!,
                  onRegenerate: () => ref
                      .read(aiSummaryControllerProvider.notifier)
                      .consentAndSummarize(
                        event: event,
                        userInterests: topicalInterests,
                      ),
                ),
              },
            ],
          );
        },
      ),
    );
  }
}

class _ConsentDisclosureCard extends StatelessWidget {
  const _ConsentDisclosureCard({
    required this.onConsent,
    required this.onDecline,
  });

  final VoidCallback onConsent;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Row(
              children: <Widget>[
                Icon(Icons.auto_awesome, color: Color(0xFF1E56A0)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Before we generate your summary',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'To create key takeaways, the app will send only the event '
              'title, description, agenda, and category over HTTPS to the '
              'Google Gemini API.',
            ),
            const SizedBox(height: 8),
            const Text(
              'No personal information (name, email, or student ID) is sent. '
              'The summary is advisory only — the app will not RSVP or change '
              'anything automatically.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: <Widget>[
                FilledButton.icon(
                  onPressed: onConsent,
                  icon: const Icon(Icons.check),
                  label: const Text('Agree & Generate Summary'),
                ),
                OutlinedButton(
                  onPressed: onDecline,
                  child: const Text('Decline'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RefusedCard extends StatelessWidget {
  const _RefusedCard({required this.onReviewDisclosure});

  final VoidCallback onReviewDisclosure;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Row(
              children: <Widget>[
                Icon(Icons.privacy_tip_outlined, color: Colors.blueGrey),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'AI summary declined',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'No event text was sent to the AI service. You can still read '
              'the full event description above.',
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onReviewDisclosure,
              child: const Text('Review Disclosure'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Generating summary...'),
            SizedBox(height: 4),
            Text(
              'This may take a few seconds on a slow connection.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({
    required this.message,
    required this.onRetry,
    required this.onDecline,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Row(
              children: <Widget>[
                Icon(Icons.cloud_off, color: Colors.red),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Summary unavailable',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(message),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: <Widget>[
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
                OutlinedButton(
                  onPressed: onDecline,
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryResultCard extends StatelessWidget {
  const _SummaryResultCard({
    required this.result,
    required this.onRegenerate,
  });

  final AiSummaryResult result;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.amber.shade50,
            border: Border.all(color: Colors.amber.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.info_outline, color: Colors.amber.shade900, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  result.disclaimer,
                  style: TextStyle(color: Colors.amber.shade900, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'AI-Generated Takeaways:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E56A0),
          ),
        ),
        const SizedBox(height: 8),
        for (final String takeaway in result.takeaways)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(takeaway, style: const TextStyle(fontSize: 14)),
                ),
              ],
            ),
          ),
        if (result.relevanceTags.isNotEmpty) ...<Widget>[
          const SizedBox(height: 20),
          const Text(
            'Topical Relevance:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E56A0),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              for (final String tag in result.relevanceTags)
                Chip(
                  label: Text(tag),
                  backgroundColor: const Color(0xFFE3F2FD),
                  labelStyle: const TextStyle(
                    color: Color(0xFF1E56A0),
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: onRegenerate,
          icon: const Icon(Icons.refresh),
          label: const Text('Regenerate Summary'),
        ),
      ],
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 48, color: iconColor),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
