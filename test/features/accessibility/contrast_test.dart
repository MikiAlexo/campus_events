import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/theme/app_theme.dart';

/// WCAG 2.1 relative luminance of a color.
double _luminance(Color color) {
  double channel(double value) {
    if (value <= 0.03928) {
      return value / 12.92;
    }
    return math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

/// WCAG 2.1 contrast ratio between two opaque colors.
double _contrastRatio(Color foreground, Color background) {
  final double first = _luminance(foreground);
  final double second = _luminance(background);
  final double lighter = math.max(first, second);
  final double darker = math.min(first, second);
  return (lighter + 0.05) / (darker + 0.05);
}

void _expectReadable(
  String label,
  Color foreground,
  Color background,
) {
  final double ratio = _contrastRatio(foreground, background);
  expect(
    ratio,
    greaterThanOrEqualTo(4.5),
    reason: '$label contrast ratio is ${ratio.toStringAsFixed(2)} '
        '(needs at least 4.5 for normal text)',
  );
}

void main() {
  group('Theme text contrast meets WCAG AA (4.5:1)', () {
    for (final MapEntry<String, ThemeData> entry in <String, ThemeData>{
      'light': AppTheme.lightTheme,
      'dark': AppTheme.darkTheme,
    }.entries) {
      test('${entry.key} theme text colors are readable', () {
        final ColorScheme scheme = entry.value.colorScheme;

        _expectReadable(
          '${entry.key}: onSurface on surface',
          scheme.onSurface,
          scheme.surface,
        );
        _expectReadable(
          '${entry.key}: onSurfaceVariant on surface',
          scheme.onSurfaceVariant,
          scheme.surface,
        );
        _expectReadable(
          '${entry.key}: onSurfaceVariant on surfaceContainerHighest',
          scheme.onSurfaceVariant,
          scheme.surfaceContainerHighest,
        );
        _expectReadable(
          '${entry.key}: onSurface on surfaceContainerHighest',
          scheme.onSurface,
          scheme.surfaceContainerHighest,
        );
        _expectReadable(
          '${entry.key}: error on surface',
          scheme.error,
          scheme.surface,
        );
        _expectReadable(
          '${entry.key}: primary on surface',
          scheme.primary,
          scheme.surface,
        );
        _expectReadable(
          '${entry.key}: onError on error',
          scheme.onError,
          scheme.error,
        );
        _expectReadable(
          '${entry.key}: onErrorContainer on errorContainer',
          scheme.onErrorContainer,
          scheme.errorContainer,
        );
        _expectReadable(
          '${entry.key}: onPrimaryContainer on primaryContainer',
          scheme.onPrimaryContainer,
          scheme.primaryContainer,
        );
      });
    }
  });
}
