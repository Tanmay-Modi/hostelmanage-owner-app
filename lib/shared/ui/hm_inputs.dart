import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import 'hm_core.dart';
import 'hm_widgets.dart';
import '../../core/l10n/l10n.dart';

/// Outline state of an input-like surface.
enum HmRing { none, subtle, focus, error, success }

/// Decoration for every input-like surface (text fields, pickers, phone and
/// OTP boxes). The outline is an outside-aligned [Border] rather than a spread
/// [BoxShadow]: `BoxDecoration` paints a spread shadow on the inflated rect but
/// keeps the original corner radius, so a shadow "ring" comes out visibly
/// thicker on the rounded corners than on the straight edges. An outside
/// border keeps the same width all the way round and takes no layout space.
BoxDecoration hmFieldBox(HmPalette c, {required Color color, required double radius, HmRing ring = HmRing.none}) {
  final (Color? stroke, double width) = switch (ring) {
    HmRing.focus => (c.primary, 2.0),
    HmRing.error => (c.dangerFill, 1.5),
    HmRing.success => (c.successFill, 1.5),
    HmRing.subtle => (c.border, 1.0),
    HmRing.none => (null, 0.0),
  };
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: stroke == null ? null : Border.all(color: stroke, width: width, strokeAlign: BorderSide.strokeAlignOutside),
    boxShadow: stroke == null ? c.sh1 : null,
  );
}

/// `.seg` — sunken pill track with a sliding card pill (280ms spring).
class HmSegmented<V> extends StatelessWidget {
  const HmSegmented({super.key, required this.options, required this.value, required this.onChanged});
  final List<(V, String)> options;
  final V value;
  final ValueChanged<V> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final i = options.indexWhere((o) => o.$1 == value).clamp(0, options.length - 1);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.sunken, borderRadius: BorderRadius.circular(999)),
      child: LayoutBuilder(builder: (ctx, cons) {
        // .seg-pill width: calc((100% - 6px)/n) of the padded box
        final w = (cons.maxWidth + 8 - 6) / options.length;
        final step = cons.maxWidth / options.length;
        return SizedBox(
          height: 38,
          child: Stack(children: [
            AnimatedPositioned(
              duration: AppDurations.seg,
              curve: kSpring,
              left: i * step,
              top: 0,
              bottom: 0,
              width: w,
              child: Container(decoration: BoxDecoration(color: c.segPill, borderRadius: BorderRadius.circular(999), boxShadow: AppShadows.segPill)),
            ),
            Row(children: [
              for (final o in options)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(o.$1),
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: hmText(13.5, w: 700, color: o.$1 == value ? c.text : c.text2),
                        child: Text(o.$2, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ),
                ),
            ]),
          ]),
        );
      }),
    );
  }
}

/// `.chips` — horizontally scrolling filter pills, bleeding 16px each side.
class HmChips<V> extends StatelessWidget {
  const HmChips({super.key, required this.options, required this.value, required this.onChanged, this.bleed = 16});
  final List<(V, String, int?)> options;
  final V value;
  final ValueChanged<V> onChanged;
  final double bleed;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(-bleed, 0),
      child: SizedBox(
        width: MediaQuery.sizeOf(context).width,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          padding: EdgeInsets.fromLTRB(bleed, 2, bleed, 4),
          child: Row(children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              HmChip(label: options[i].$2, count: options[i].$3, on: options[i].$1 == value, onTap: () => onChanged(options[i].$1)),
            ],
          ]),
        ),
      ),
    );
  }
}

/// `.chip` (and `.chip.on`).
class HmChip extends StatelessWidget {
  const HmChip({super.key, required this.label, this.count, this.on = false, this.onTap, this.icon, this.leading});
  final String label;
  final int? count;
  final bool on;
  final VoidCallback? onTap;
  final String? icon;
  final Widget? leading;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fg = on ? Colors.white : c.text2;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(color: on ? c.primaryBtn : c.card, borderRadius: BorderRadius.circular(999), boxShadow: on ? AppShadows.chipOn : c.sh1),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (leading != null) ...[leading!, const SizedBox(width: 6)],
          if (icon != null) ...[HmIcon(icon!, size: 14, sw: 2, color: fg), const SizedBox(width: 6)],
          Text(label, style: hmText(13.5, w: 600, color: fg)),
          if (count != null) ...[
            const SizedBox(width: 6),
            Container(
              constraints: const BoxConstraints(minWidth: 20),
              height: 20,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(color: on ? c.chipOnCnt : c.sunken, borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.center,
              child: Text('$count', style: hmText(11.5, w: 600, color: on ? Colors.white : c.text2)),
            ),
          ],
        ]),
      ),
    );
  }
}

/// `.search` — 48px sunken pill with icon and optional clear button.
class HmSearchField extends StatefulWidget {
  const HmSearchField({super.key, required this.hint, this.controller, this.onChanged, this.autofocus = false, this.readOnly = false});
  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final bool readOnly;
  @override
  State<HmSearchField> createState() => _HmSearchFieldState();
}

class _HmSearchFieldState extends State<HmSearchField> {
  late final TextEditingController _ctl = widget.controller ?? TextEditingController();
  @override
  void initState() {
    super.initState();
    _ctl.addListener(_r);
  }

  void _r() => setState(() {});
  @override
  void dispose() {
    _ctl.removeListener(_r);
    if (widget.controller == null) _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: c.searchBg, borderRadius: BorderRadius.circular(999)),
      child: Row(children: [
        HmIcon('search', size: 18, color: c.text2),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _ctl,
            autofocus: widget.autofocus,
            readOnly: widget.readOnly,
            onChanged: widget.onChanged,
            textInputAction: TextInputAction.search,
            style: hmText(16, color: c.text),
            cursorColor: c.primary,
            decoration: hmBare(InputDecoration.collapsed(hintText: widget.hint, hintStyle: hmText(16, color: c.text3))),
          ),
        ),
        if (_ctl.text.isNotEmpty && !widget.readOnly)
          GestureDetector(
            onTap: () {
              _ctl.clear();
              widget.onChanged?.call('');
            },
            child: SizedBox(width: 28, height: 28, child: Center(child: HmIcon('xCircle', size: 18, color: c.text2))),
          ),
      ]),
    );
  }
}

/// `.field` — card with a small floating label at top-left (12px/600) and a
/// 16px input underneath (padding 27/16/9). Focus = 2px primary ring,
/// error = 1.5px danger ring. Inside sheets: card-2 + 1px border ring.
class HmField extends StatefulWidget {
  const HmField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.maxLines = 1,
    this.minLines,
    this.error = false,
    this.onChanged,
    this.readOnly = false,
    this.icon,
    this.prefixText,
    this.suffix,
    this.inSheet = false,
    this.validator,
    this.textCapitalization = TextCapitalization.none,
    this.obscure = false,
    this.onTap,
    this.autofocus = false,
    this.maxLength,
    this.textAlign = TextAlign.start,
    this.style,
    this.enabled = true,
    this.focusNode,
  });
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final int? minLines;
  final bool error;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final String? icon;
  final String? prefixText;
  final Widget? suffix;
  final bool inSheet;
  final FormFieldValidator<String>? validator;
  final TextCapitalization textCapitalization;
  final bool obscure;
  final VoidCallback? onTap;
  final bool autofocus;
  final int? maxLength;
  final TextAlign textAlign;
  final TextStyle? style;
  final bool enabled;
  final FocusNode? focusNode;

  @override
  State<HmField> createState() => _HmFieldState();
}

class _HmFieldState extends State<HmField> {
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  String? _vErr;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_r);
  }

  void _r() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_r);
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  /// A fixed prefix such as "+91" sits on the same line and baseline as the
  /// typed text, in the same size, so the two read as one value.
  Widget _withPrefix(HmPalette c, Widget field) {
    final prefix = widget.prefixText;
    if (prefix == null) return field;
    return Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
      Text(prefix, style: hmText(16, w: 600, color: c.text2)),
      const SizedBox(width: 8),
      Expanded(child: field),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final hasErr = widget.error || _vErr != null;
    final ring = _focus.hasFocus
        ? HmRing.focus
        : hasErr
            ? HmRing.error
            : widget.inSheet
                ? HmRing.subtle
                : HmRing.none;
    final hasIcon = widget.icon != null;
    final leftPad = hasIcon ? 44.0 : 16.0;
    final multi = widget.maxLines > 1 || (widget.minLines ?? 1) > 1;
    return FormField<String>(
      validator: widget.validator == null ? null : (_) => widget.validator!(widget.controller?.text),
      builder: (state) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _vErr != state.errorText) setState(() => _vErr = state.errorText);
        });
        return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: hmFieldBox(c, color: widget.inSheet ? c.card2 : c.card, radius: 20, ring: ring),
            child: Stack(children: [
              Positioned(left: leftPad, top: 8, right: 16, child: IgnorePointer(child: Text(widget.label, style: hmText(12, w: 600, color: c.text2), maxLines: 1, overflow: TextOverflow.ellipsis))),
              if (widget.icon != null) Positioned(left: 14, top: 0, bottom: 0, child: Center(child: HmIcon(widget.icon!, size: 18, color: c.text2))),
              Padding(
                padding: EdgeInsets.fromLTRB(leftPad, 27, widget.suffix != null ? 40 : 16, 9),
                child: _withPrefix(
                  c,
                  TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    enabled: widget.enabled,
                    keyboardType: multi ? TextInputType.multiline : widget.keyboardType,
                    inputFormatters: [
                      if (widget.maxLength != null) LengthLimitingTextInputFormatter(widget.maxLength),
                      ...?widget.inputFormatters,
                    ],
                    maxLines: multi ? null : 1,
                    minLines: multi ? (widget.minLines ?? 3) : null,
                    readOnly: widget.readOnly,
                    onTap: widget.onTap,
                    autofocus: widget.autofocus,
                    obscureText: widget.obscure,
                    textAlign: widget.textAlign,
                    textCapitalization: widget.textCapitalization,
                    onChanged: (v) {
                      if (_vErr != null) state.validate();
                      widget.onChanged?.call(v);
                    },
                    style: widget.style ?? hmText(16, color: widget.readOnly ? c.text2 : c.text, height: multi ? 1.4 : null),
                    cursorColor: c.primary,
                    decoration: hmBare(InputDecoration.collapsed(hintText: widget.hint, hintStyle: hmText(16, color: c.text3))),
                  ),
                ),
              ),
              if (widget.suffix != null) Positioned(right: 14, top: 0, bottom: 0, child: Center(child: widget.suffix!)),
            ]),
          ),
          if (_vErr != null) FieldError(_vErr!),
        ]);
      },
    );
  }
}

/// `.field` containing a `.select-btn` (opens a picker / sheet).
class HmSelectField extends StatelessWidget {
  const HmSelectField({super.key, required this.label, this.value, this.placeholder, this.onTap, this.error = false, this.inSheet = false, this.valueWidget});
  final String label;
  final String? value;
  final String? placeholder;
  final VoidCallback? onTap;
  final bool error;
  final bool inSheet;
  final Widget? valueWidget;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        decoration: hmFieldBox(c, color: inSheet ? c.card2 : c.card, radius: 20, ring: error ? HmRing.error : inSheet ? HmRing.subtle : HmRing.none),
        child: Stack(children: [
          Positioned(left: 16, top: 8, right: 40, child: Text(label, style: hmText(12, w: 600, color: c.text2), maxLines: 1)),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 27, 40, 9),
            child: valueWidget ?? Text(value ?? placeholder ?? tr('Select'), style: hmText(16, color: value == null ? c.text3 : c.text), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          Positioned(right: 14, top: 0, bottom: 0, child: Center(child: HmIcon('down', size: 18, color: c.text2))),
        ]),
      ),
    );
  }
}

/// `.f-err` — 13px/500 danger line with alert icon.
class FieldError extends StatelessWidget {
  const FieldError(this.text, {super.key, this.top = 6});
  final String text;
  final double top;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: EdgeInsets.fromLTRB(4, top, 4, 0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 2), child: HmIcon('alert', size: 14, sw: 2.2, color: c.danger)),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: hmText(13, w: 500, color: c.danger))),
      ]),
    );
  }
}

/// `.f-hint`.
class FieldHint extends StatelessWidget {
  const FieldHint(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(4, 6, 4, 0), child: Text(text, style: hmText(12.5, color: context.c.text2)));
}

/// `.form-sec` — section with a `.label` heading (margin-top 20).
class FormSection extends StatelessWidget {
  const FormSection({super.key, this.label, required this.children, this.top = 20, this.gap = 10});
  final String? label;
  final List<Widget> children;
  final double top;
  final double gap;
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: top),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (label != null) Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 8), child: Text(label!.toUpperCase(), style: T.label(context))),
          for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(height: gap), children[i]],
        ]),
      );
}

/// `.field-grid` — two fields side by side, gap 10.
class FieldGrid extends StatelessWidget {
  const FieldGrid({super.key, required this.left, required this.right});
  final Widget left, right;
  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: left), const SizedBox(width: 10), Expanded(child: right)]);
}

/// `.toggle` — 51×31 iOS switch; on = #3FA36B; thumb slides 20px (250ms spring).
class HmToggle extends StatelessWidget {
  const HmToggle({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: SizedBox(
          width: 51,
          height: 31,
          child: Stack(children: [
            AnimatedContainer(duration: const Duration(milliseconds: 220), decoration: BoxDecoration(color: value ? const Color(0xFF3FA36B) : c.toggleTrack, borderRadius: BorderRadius.circular(16))),
            AnimatedPositioned(
              duration: AppDurations.toggle,
              curve: kSpring,
              top: 2,
              left: value ? 22 : 2,
              child: Container(width: 27, height: 27, decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: AppShadows.toggleThumb)),
            ),
          ]),
        ),
      ),
    );
  }
}

/// `.li.plain` row with a trailing toggle (`label.li.plain`).
class ToggleRow extends StatelessWidget {
  const ToggleRow({super.key, required this.icon, required this.tone, required this.title, this.subtitle, required this.value, required this.onChanged});
  final String icon;
  final Tone tone;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) => HmListItem(
        leading: HmTile(icon: icon, tone: tone, size: 36),
        title: title,
        subtitle: subtitle,
        trailing: HmToggle(value: value, onChanged: onChanged),
        onTap: onChanged == null ? null : () => onChanged!(!value),
      );
}

/// `.check-row` with `.cbox` (square, radius 7) or `.cbox.radio` (circle).
class HmCheckRow extends StatelessWidget {
  const HmCheckRow({super.key, required this.checked, required this.onTap, required this.child, this.radio = false, this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12)});
  final bool checked;
  final VoidCallback onTap;
  final Widget child;
  final bool radio;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: padding,
        child: Row(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: checked ? c.primaryBtn : Colors.transparent,
              shape: radio ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: radio ? null : BorderRadius.circular(7),
              border: Border.all(color: checked ? c.primaryBtn : c.text3, width: 2),
            ),
            alignment: Alignment.center,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: checked ? 1 : 0,
              child: AnimatedScale(duration: const Duration(milliseconds: 150), scale: checked ? 1 : .5, child: const HmIcon('check', size: 13, sw: 3, color: Colors.white)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: DefaultTextStyle(style: hmText(15, color: c.text), child: child)),
        ]),
      ),
    );
  }
}

/// `.upload` — dashed 1.5px text-3 border, radius 22; `.done` = solid success.
class HmUpload extends StatelessWidget {
  const HmUpload({super.key, required this.title, required this.subtitle, this.done = false, this.onTap, this.leading, this.trailing});
  final String title;
  final String subtitle;
  final bool done;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final body = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: done ? c.successSoft : c.card,
        borderRadius: BorderRadius.circular(22),
        border: done ? Border.all(color: c.successFill, width: 1.5) : null,
      ),
      child: Row(children: [
        leading ?? HmTile(icon: done ? 'image' : 'camera', tone: Tone.indigo, iconSize: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: hmText(15, w: 600, color: c.text)),
            Text(subtitle, style: hmText(13, color: c.text2)),
          ]),
        ),
        const SizedBox(width: 12),
        trailing ?? (done ? HmIcon('checkCircle', size: 22, sw: 2, color: c.success) : HmIcon('plus', size: 20, sw: 2, color: c.text)),
      ]),
    );
    return GestureDetector(onTap: onTap, child: done ? body : DashedBorder(color: c.text3, radius: 22, child: body));
  }
}

/// `.stepper` — progress segments; filled ones grow in (350ms ease).
class HmStepperBar extends StatelessWidget {
  const HmStepperBar({super.key, required this.total, required this.current});
  final int total, current;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Row(children: [
        for (var i = 1; i <= total; i++) ...[
          if (i > 1) const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(color: c.sunken, borderRadius: BorderRadius.circular(2)),
              clipBehavior: Clip.antiAlias,
              alignment: Alignment.centerLeft,
              child: i <= current
                  ? TweenAnimationBuilder<double>(
                      key: ValueKey('step$i-$current'),
                      tween: Tween(begin: i == current ? 0 : 1, end: 1),
                      duration: const Duration(milliseconds: 350),
                      curve: kEase,
                      builder: (_, v, __) => FractionallySizedBox(widthFactor: v, child: Container(color: c.primaryBtn)),
                    )
                  : null,
            ),
          ),
        ],
      ]),
    );
  }
}

/// `+`/`−` stepper control used in register step 3.
class NumberStepper extends StatelessWidget {
  const NumberStepper({super.key, required this.value, required this.onChanged, this.min = 1, this.max = 20});
  final int value, min, max;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      HmIconButton(icon: 'minus', size: 36, filled: true, onTap: () => onChanged((value - 1).clamp(min, max)), child: Text('−', style: hmText(20, w: 600, color: c.text, height: 1))),
      const SizedBox(width: 8),
      SizedBox(width: 22, child: Text('$value', textAlign: TextAlign.center, style: hmText(15, w: 700, color: c.text, tabular: true))),
      const SizedBox(width: 8),
      HmIconButton(icon: 'plus', size: 36, iconSize: 18, sw: 2.2, filled: true, onTap: () => onChanged((value + 1).clamp(min, max))),
    ]);
  }
}
