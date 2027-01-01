import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/routes.dart';
import '../../../core/providers/auth_providers.dart';
import '../../../shared/ui/ui.dart';
import '../widgets/auth_ui.dart';
import '../../../core/l10n/l10n.dart';

/// Prototype `SCREENS.login` (owner sign-in).
class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final _phoneController = TextEditingController();
  final _focus = FocusNode();
  bool _loading = false;
  String _channel = 'whatsapp';
  String? _error;
  int _shake = 0;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _digits => _phoneController.text.replaceAll(RegExp(r'\D'), '');

  String? _validate() => IndianPhone.validate(_digits);

  Future<void> _submit() async {
    final err = _validate();
    if (err != null) {
      setState(() {
        _error = err;
        _shake++;
      });
      _focus.requestFocus();
      return;
    }
    setState(() => _loading = true);
    final phone = IndianPhone.e164(_digits)!;
    try {
      await ref.read(otpAuthRepositoryProvider).requestOtp(phone, channel: _channel);
      if (!mounted) return;
      Navigator.of(context).pushNamed(AppRoutes.otpVerify, arguments: {'phone': phone, 'channel': _channel});
    } catch (e) {
      if (mounted) showToast(context, friendlyError(e), kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _countryPick() {
    showHmSheet<void>(
      context,
      title: tr('Country code'),
      builder: (ctx) {
        final c = ctx.c;
        final list = [(tr('IN'), tr('India'), '+91'), (tr('AE'), tr('United Arab Emirates'), '+971'), (tr('NP'), tr('Nepal'), '+977'), (tr('BD'), tr('Bangladesh'), '+880')];
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HmList(
              inSheet: true,
              children: [
                for (var i = 0; i < list.length; i++)
                  HmListItem(
                    compact: true,
                    leading: HmTile(
                      icon: 'globe',
                      tone: Tone.slate,
                      size: 36,
                      child: Text(list[i].$1, style: hmText(12, w: 700, color: c.text2)),
                    ),
                    titleWidget: Text(list[i].$2, style: hmText(15, w: 600, color: c.text)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(list[i].$3, style: T.muted(ctx)),
                        if (i == 0) ...[const SizedBox(width: 12), HmIcon('check', size: 18, sw: 2.4, color: c.primary)],
                      ],
                    ),
                    onTap: () => Navigator.of(ctx).pop(),
                  ),
              ],
            ),
            FieldHint(tr('Hostel Manage currently supports Indian mobile numbers for OTP.')),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final focused = _focus.hasFocus;
    return AuthPage(
      children: [
        const BrandRow(),
        // Free height is shared above the form and below the footer, so the
        // form sits balanced on tall phones and nothing collapses on short ones.
        const Spacer(flex: 2),
        AuthTitle(tr('Welcome back')),
        AuthLead(child: Text(tr('Sign in to manage rent, rooms and residents across all your hostels.'))),
        _SectionLabel(tr('MOBILE NUMBER'), top: 0),
        Shake(
          trigger: _shake,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 60,
            decoration: hmFieldBox(
              c,
              color: c.card,
              radius: 999,
              ring: _error != null
                  ? HmRing.error
                  : focused
                  ? HmRing.focus
                  : HmRing.none,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _countryPick,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 92),
                    padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
                    decoration: BoxDecoration(
                      border: Border(right: BorderSide(color: c.border)),
                    ),
                    child: Semantics(
                      label: tr('Country code: India +91'),
                      button: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(tr('IN'), style: hmText(12, w: 700, color: c.text2)),
                          const SizedBox(width: 6),
                          Text('+91', style: hmText(16, w: 600, color: c.text)),
                          const SizedBox(width: 6),
                          HmIcon('down', size: 14, sw: 2, color: c.text),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: TextField(
                      controller: _phoneController,
                      focusNode: _focus,
                      keyboardType: TextInputType.phone,
                      autofillHints: const [AutofillHints.telephoneNumberNational],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10), _PhoneSpaceFormatter()],
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                      style: hmText(18, w: 600, ls: .04, color: c.text),
                      cursorColor: c.primary,
                      decoration: hmBare(
                        InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                          hintText: '98250 41873',
                          hintStyle: hmText(18, w: 500, color: c.text3),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_error != null) FieldError(_error!),
        _SectionLabel(tr('SEND CODE VIA'), top: 24),
        Row(
          children: [
            Expanded(
              child: _ChannelOption(
                on: _channel == 'whatsapp',
                icon: 'chat',
                tone: Tone.green,
                title: tr('WhatsApp'),
                sub: tr('Recommended'),
                subColor: c.success,
                onTap: () => setState(() => _channel = 'whatsapp'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ChannelOption(on: _channel == 'sms', icon: 'sms', tone: Tone.blue, title: tr('SMS'), sub: tr('Text message'), onTap: () => setState(() => _channel = 'sms')),
            ),
          ],
        ),
        const SizedBox(height: 24),
        HmButton(label: tr('Send OTP'), trailingIcon: 'arrowRight', iconSw: 2.2, block: true, loading: _loading, loadingLabel: tr('Sending code…'), onTap: _submit),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => launchUrl(Uri.parse('https://hostelmanage.in/admin/register'), mode: LaunchMode.externalApplication),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                HmIcon('building', size: 18, color: c.text),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: tr('New hostel? ')),
                          TextSpan(
                            text: tr('Register at hostelmanage.in'),
                            style: TextStyle(color: c.primary, decoration: TextDecoration.underline, decorationColor: c.primary),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      style: hmText(15, w: 750, color: c.text),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: tr('By continuing you agree to the ')),
              TextSpan(
                text: tr('Terms of Service'),
                style: TextStyle(color: c.primary, decoration: TextDecoration.underline, decorationColor: c.primary),
                recognizer: TapGestureRecognizer()..onTap = () => launchUrl(Uri.parse('https://hostelmanage.in/terms'), mode: LaunchMode.externalApplication),
              ),
              TextSpan(text: tr(' and ')),
              TextSpan(
                text: tr('Privacy Policy'),
                style: TextStyle(color: c.primary, decoration: TextDecoration.underline, decorationColor: c.primary),
                recognizer: TapGestureRecognizer()..onTap = () => launchUrl(Uri.parse('https://hostelmanage.in/privacy'), mode: LaunchMode.externalApplication),
              ),
              const TextSpan(text: '.'),
            ],
          ),
          textAlign: TextAlign.center,
          style: T.xs(context, color: c.text2),
        ),
        const Spacer(flex: 3),
      ],
    );
  }
}

/// Small caps section label above a field group. Height follows the text
/// (no fixed box), so larger system font sizes never clip it; the 12px gap
/// below also clears the selected card's 2px outline.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {required this.top});
  final String text;
  final double top;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(4, top, 4, 12),
    child: Text(text, softWrap: true, style: T.label(context).copyWith(height: 1.3)),
  );
}

/// `.ch-opt` — channel radio card.
class _ChannelOption extends StatelessWidget {
  const _ChannelOption({required this.on, required this.icon, required this.tone, required this.title, required this.sub, this.subColor, required this.onTap});
  final bool on;
  final String icon, title, sub;
  final Tone tone;
  final Color? subColor;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      button: true,
      label: title,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minHeight: 62),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: on ? c.primarySoft : c.card,
            borderRadius: BorderRadius.circular(22),
            // Same 2px border on both cards, drawn inside: selecting one only
            // changes colours, never its size or position.
            border: Border.all(color: on ? c.primaryBtn : c.border, width: 2),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Row(
                children: [
                  HmTile(icon: icon, tone: tone, size: 36, iconSize: 18),
                  const SizedBox(width: 10),
                  Flexible(
                    // Keeps clear of the radio dot; on narrow phones the labels
                    // shrink to one line instead of breaking mid-word.
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(title, maxLines: 1, style: hmText(15, w: 600, color: c.text)),
                            Text(
                              sub,
                              maxLines: 1,
                              style: hmText(12, w: subColor != null ? 650 : 400, color: subColor ?? c.text2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 0,
                right: 0,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: on ? c.primaryBtn : c.text3, width: on ? 5.5 : 2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `fmtPhone` — "98250 41873".
class _PhoneSpaceFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final d = newValue.text.replaceAll(RegExp(r'\D'), '');
    final t = d.length > 5 ? '${d.substring(0, 5)} ${d.substring(5)}' : d;
    return TextEditingValue(
      text: t,
      selection: TextSelection.collapsed(offset: t.length),
    );
  }
}
