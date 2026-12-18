import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_theme.dart';
import 'hm_core.dart';
import 'hm_widgets.dart';

/// `.timeline` / `.tl-item` — 34px tiles joined by a 1.5px line.
class Timeline extends StatelessWidget {
  const Timeline({super.key, required this.items});
  final List<TimelineItem> items;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < items.length; i++)
          Stack(children: [
            if (i < items.length - 1) Positioned(left: 16, top: 44, bottom: -10, child: Container(width: 1.5, color: c.border)),
            items[i],
          ]),
      ]),
    );
  }
}

class TimelineItem extends StatelessWidget {
  const TimelineItem({super.key, required this.icon, required this.tone, required this.title, this.sub, this.onTap, this.titleStyle});
  final String icon;
  final Tone tone;
  final Widget title;
  final Widget? sub;
  final VoidCallback? onTap;
  final TextStyle? titleStyle;
  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        HmTile(icon: icon, tone: tone, size: 34, iconSize: 16),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            DefaultTextStyle.merge(style: titleStyle ?? hmText(14, height: 1.35, color: context.c.text), child: title),
            if (sub != null) DefaultTextStyle.merge(style: T.xs(context).copyWith(color: context.c.text2), child: sub!),
          ]),
        ),
      ]),
    );
    return onTap == null ? row : Pressable(onTap: onTap, scale: 1, child: row);
  }
}

/// `.status-steps` — numbered steps with done/current states.
class StatusSteps extends StatelessWidget {
  const StatusSteps({super.key, required this.steps, required this.current, this.allDone = false});
  final List<String> steps;
  final int current;
  final bool allDone;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: LayoutBuilder(builder: (context, cons) {
        final w = cons.maxWidth / steps.length;
        return Stack(children: [
          for (var i = 1; i < steps.length; i++)
            Positioned(
              top: 12,
              left: w * (i - 1) + w / 2,
              width: w,
              child: Container(height: 2, color: (allDone || i - 1 < current) ? c.successFill : c.border),
            ),
          Row(children: [
            for (var i = 0; i < steps.length; i++)
              Expanded(
                child: Column(children: [
                  Builder(builder: (_) {
                    final done = allDone || i < current;
                    final cur = !allDone && i == current;
                    return Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done ? c.successFill : (cur ? c.primaryBtn : c.sunken),
                        boxShadow: cur ? [BoxShadow(color: c.primarySoft, spreadRadius: 4)] : null,
                      ),
                      alignment: Alignment.center,
                      child: done
                          ? const HmIcon('check', size: 14, sw: 3, color: Colors.white)
                          : Text('${i + 1}', style: hmText(11.5, w: 600, color: cur ? Colors.white : c.text2)),
                    );
                  }),
                  const SizedBox(height: 6),
                  Text(steps[i], textAlign: TextAlign.center, style: hmText(11.5, w: 600, color: c.text2)),
                ]),
              ),
          ]),
        ]);
      }),
    );
  }
}

/// `.qr` — white rounded box showing a QR delivered by the backend as a
/// `data:` URI (PNG or SVG). Nothing is generated on the device.
class DataUriQr extends StatelessWidget {
  const DataUriQr({super.key, required this.dataUri, this.size = 180});
  final String dataUri;
  final double size;
  @override
  Widget build(BuildContext context) {
    Widget img;
    try {
      final data = UriData.parse(dataUri);
      if (data.mimeType.contains('svg')) {
        img = SvgPicture.string(data.isBase64 ? utf8.decode(data.contentAsBytes()) : data.contentAsString(), width: size, height: size);
      } else {
        img = Image.memory(data.contentAsBytes(), width: size, height: size, filterQuality: FilterQuality.none);
      }
    } catch (_) {
      img = SizedBox(width: size, height: size);
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: context.c.sh1),
      child: img,
    );
  }
}

/// `.btn-row` — equal-width buttons with a 10px gap.
class BtnRow extends StatelessWidget {
  const BtnRow({super.key, required this.children, this.flex});
  final List<Widget> children;

  /// Relative widths (e.g. `[1, 2]` for the prototype's `flex:.5` Back button).
  final List<int>? flex;
  @override
  Widget build(BuildContext context) => Row(children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(flex: flex != null && i < flex!.length ? flex![i] : 1, child: children[i]),
        ],
      ]);
}
