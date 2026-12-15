import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';

/// `.otp-boxes` — 6-column grid, each box 58px height / 24px / 700 font,
/// centered; `.err` state tints all boxes' shadow red.
class OtpBoxes extends StatelessWidget {
  const OtpBoxes({
    super.key,
    required this.controllers,
    required this.focusNodes,
    required this.hasError,
    required this.onChanged,
    required this.onBackspace,
  });

  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final bool hasError;
  final void Function(int index, String value) onChanged;
  final void Function(int index) onBackspace;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(controllers.length, (i) {
        return SizedBox(
          width: 48,
          height: 58,
          child: KeyboardListener(
            focusNode: FocusNode(skipTraversal: true),
            onKeyEvent: (event) {
              if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.backspace && controllers[i].text.isEmpty) {
                onBackspace(i);
              }
            },
            child: TextField(
              controller: controllers[i],
              focusNode: focusNodes[i],
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              maxLength: 1,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: colors.textPrimary),
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: colors.surface,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide(color: hasError ? colors.danger : colors.border, width: hasError ? 1.5 : 1.4),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide(color: hasError ? colors.danger : colors.border, width: hasError ? 1.5 : 1.4),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide(color: hasError ? colors.danger : colors.primary, width: 2),
                ),
              ),
              onChanged: (value) => onChanged(i, value),
            ),
          ),
        );
      }),
    );
  }
}

/// `.shake` — 20%/60%{translateX(-6px)} 40%/80%{translateX(6px)} over .4s —
/// shared form-error feedback used by OTP boxes and phone-field validation.
class ShakeOffset {
  ShakeOffset(TickerProvider vsync)
      : controller = AnimationController(vsync: vsync, duration: const Duration(milliseconds: 400)) {
    offset = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -6.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 6.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: -6.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 6.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: 0.0), weight: 20),
    ]).animate(controller);
  }

  final AnimationController controller;
  late final Animation<double> offset;

  void shake() => controller.forward(from: 0);

  void dispose() => controller.dispose();
}
