import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/features/events/presentation/ai_event_summary_screen.dart';

void main() {
  testWidgets('AiEventSummaryScreen shows takeaways and relevance tags',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AiEventSummaryScreen(eventId: 'event-1')),
    );
    await tester.pumpAndSettle();

    expect(find.text('AI Event Summary'), findsOneWidget);
    expect(find.text('AI-Generated Takeaways:'), findsOneWidget);
    expect(
      find.textContaining('practical implementation of Flutter concepts'),
      findsOneWidget,
    );
    expect(find.text('Topical Relevance:'), findsOneWidget);
    expect(find.widgetWithText(Chip, 'Flutter'), findsOneWidget);
    expect(find.widgetWithText(Chip, 'UI/UX'), findsOneWidget);
  });
}
