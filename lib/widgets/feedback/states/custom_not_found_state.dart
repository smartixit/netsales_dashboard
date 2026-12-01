import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';

/// 404 state presented with the central Forui component layer.
class CustomNotFoundState extends StatelessWidget {
  const CustomNotFoundState({super.key});

  @override
  Widget build(BuildContext context) {
    return ForuiScaffold(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ForuiCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.search_off_rounded, size: 44),
                const SizedBox(height: 16),
                Text(
                  'الصفحة المطلوبة غير موجودة',
                  textAlign: TextAlign.center,
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'قد يكون الرابط غير صحيح أو أن الصفحة لم تعد متاحة.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
