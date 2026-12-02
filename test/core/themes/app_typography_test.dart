import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';

void main() {
  group('AppTypography desktop supporting text', () {
    test('keeps captions and badges readable at desktop scale', () {
      expect(AppTypography.caption.fontSize, 12);
      expect(AppTypography.badgeText.fontSize, 12);
    });

    test('keeps small body and label text at least 12 logical pixels', () {
      expect(AppTypography.bodySmall.fontSize, 12);
      expect(AppTypography.labelSmall.fontSize, 12);
    });
  });
}
