import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../core/theme/app_theme.dart';

/// `.phone-field` — pill-shaped compound input, 60px height, `.cc` country-code
/// segment separated by `1px solid var(--border)`. The prototype's `.cc` opens
/// a country-code picker sheet; this app is India-only today (no such sheet
/// exists), so the segment is rendered as a static "+91" label rather than a
/// tappable button — a flagged discrepancy, not an oversight.
class PhoneField extends StatelessWidget {
  const PhoneField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return FormField<String>(
      validator: (_) {
        final digits = controller.text.replaceAll(RegExp(r'[^0-9]'), '');
        if (digits.length < 10) return 'Enter a valid mobile number';
        return null;
      },
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 60,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                boxShadow: field.hasError
                    ? [BoxShadow(color: colors.danger, blurRadius: 0, spreadRadius: 1.5)]
                    : context.shadows.card,
              ),
              child: Row(
                children: [
                  const SizedBox(width: 18),
                  Text('+91', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: colors.textPrimary)),
                  Container(margin: const EdgeInsets.symmetric(horizontal: 12), width: 1, height: 24, color: colors.border),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: 0.72),
                      decoration: const InputDecoration(
                        hintText: '98250 41873',
                        counterText: '',
                        border: InputBorder.none,
                        isCollapsed: true,
                      ),
                      onChanged: (_) => field.didChange(controller.text),
                    ),
                  ),
                  const SizedBox(width: 18),
                ],
              ),
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 4, top: 6),
                child: Row(
                  children: [
                    Icon(LucideIcons.triangle_exclamation_point, size: 14, color: colors.danger),
                    const SizedBox(width: 4),
                    Text(field.errorText ?? '', style: TextStyle(color: colors.danger, fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
