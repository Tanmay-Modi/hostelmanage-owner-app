import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/auth_providers.dart';
import '../../../shared/ui/ui.dart';
import '../widgets/auth_ui.dart';
import '../../../core/l10n/l10n.dart';

/// Prototype `SCREENS.otp`.
class OtpVerifyScreen extends ConsumerStatefulWidget {
  const OtpVerifyScreen({super.key, required this.phone, this.channel = 'whatsapp'});

  final String phone;
  final String channel;

  @override
  ConsumerState<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

enum _OtpState { idle, error, ok }

class _OtpVerifyScreenState extends ConsumerState<OtpVerifyScreen> {
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  late final List<FocusNode> _focusNodes = List.generate(6, (i) => FocusNode(onKeyEvent: (n, e) => _onKey(i, e)));
  bool _loading = false;
  int _countdown = 30;
  Timer? _timer;
  _OtpState _state = _OtpState.idle;
  String? _error;
  int _shake = 0;

  bool get _wa => widget.channel == 'whatsapp';
  String get _via => _wa ? tr('WhatsApp') : tr('SMS');

  @override
  void initState() {
    super.initState();
    _startTimer();
    for (final f in _focusNodes) {
      f.addListener(() => setState(() {}));
    }
    // focus after the push transition (prototype: 380ms)
    Future.delayed(const Duration(milliseconds: 380), () {
      if (mounted) _focusNodes[0].requestFocus();
    });
  }

  void _startTimer() {
    _countdown = 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_countdown <= 0) {
        t.cancel();
      } else {
        setState(() => _countdown--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otpCode => _controllers.map((c) => c.text).join();

  KeyEventResult _onKey(int i, KeyEvent e) {
    if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.backspace && _controllers[i].text.isEmpty && i > 0) {
      _controllers[i - 1].clear();
      _focusNodes[i - 1].requestFocus();
      _changed();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _onInput(int i, String v) {
    final d = v.replaceAll(RegExp(r'\D'), '');
    if (d.length > 1) {
      // paste / SMS autofill: spread digits across the boxes
      final t = d.length >= 6 ? d.substring(0, 6) : d;
      if (t.length == 6 || i == 0) {
        for (var j = 0; j < 6; j++) {
          _controllers[j].text = j < t.length ? t[j] : '';
        }
        _focusNodes[(t.length - 1).clamp(0, 5)].requestFocus();
      } else {
        _controllers[i].text = d.substring(d.length - 1);
        if (i < 5) _focusNodes[i + 1].requestFocus();
      }
    } else {
      _controllers[i].text = d;
      if (d.isNotEmpty && i < 5) _focusNodes[i + 1].requestFocus();
    }
    _changed();
  }

  void _changed() {
    setState(() {
      _state = _OtpState.idle;
      _error = null;
    });
    if (_otpCode.length == 6) _verify();
  }

  Future<void> _verify() async {
    final code = _otpCode;
    if (code.length < 6 || _loading) return;
    setState(() => _loading = true);
    try {
      final (token, session) = await ref.read(otpAuthRepositoryProvider).verifyOtp(widget.phone, code, channel: widget.channel);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _state = _OtpState.ok;
      });
      await Future.delayed(const Duration(milliseconds: 450));
      await ref.read(sessionControllerProvider.notifier).setAuthenticated(token, session);
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.shell, (route) => false);
    } catch (e) {
      if (!mounted) return;
      final wrongCode = e is ApiException && (e.statusCode == 400 || e.statusCode == 401 || e.statusCode == 422);
      setState(() {
        _loading = false;
        _state = _OtpState.error;
        _error = wrongCode ? tr('That code is wrong or has expired. Check the message, or ask for a new code.') : friendlyError(e);
        _shake++;
        for (final c in _controllers) {
          c.clear();
        }
      });
      _focusNodes[0].requestFocus();
    }
  }

  Future<void> _resend() async {
    final ok = await runGuarded(context, () => ref.read(otpAuthRepositoryProvider).requestOtp(widget.phone, channel: widget.channel));
    if (!ok || !mounted) return;
    setState(_startTimer);
    showToast(context, tr('New code sent on {0}', [_via]), kind: ToastKind.info);
  }

  String get _displayPhone {
    final d = widget.phone.replaceAll(RegExp(r'\D'), '');
    final local = d.length > 10 ? d.substring(d.length - 10) : d;
    return '+91 ${fmtPhone(local)}';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final ok = _state == _OtpState.ok;
    return AuthPage(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        HmIconButton(icon: 'left', iconSize: 22, sw: 2, filled: true, semanticLabel: tr('Back'), onTap: () => Navigator.of(context).maybePop()),
        HmBadge(_via, tone: _wa ? Tone.green : Tone.blue, icon: _wa ? 'chat' : 'sms'),
      ]),
      AuthTitle(tr('Enter the code'), top: 28),
      AuthLead(
        child: Text.rich(TextSpan(children: [
          TextSpan(text: tr('We sent a 6-digit code on {0} to ', [_via])),
          TextSpan(text: _displayPhone, style: TextStyle(color: c.text, fontWeight: FontWeight.w700)),
          const TextSpan(text: '. '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: GestureDetector(
              onTap: () => Navigator.of(context).maybePop(),
              child: Text(tr('Change number'), style: hmText(15.5, w: 600, color: c.primary)),
            ),
          ),
        ])),
      ),
      const SizedBox(height: 8),
      Shake(
        trigger: _shake,
        child: Semantics(
          label: tr('One-time code'),
          child: Row(children: [
            for (var i = 0; i < 6; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _box(i, c, ok)),
            ],
          ]),
        ),
      ),
      SizedBox(height: 26, child: _error != null ? FieldError(_error!) : null),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _countdown > 0
            ? Text.rich(TextSpan(children: [
                TextSpan(text: tr('Resend code in ')),
                TextSpan(text: '0:${_countdown.toString().padLeft(2, '0')}', style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: [FontFeature.tabularFigures()])),
              ]), style: T.small(context, color: c.text2))
            : Text(tr('Didn’t get it?'), style: T.small(context, color: c.text2)),
        if (_countdown <= 0)
          GestureDetector(
            onTap: _resend,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36),
              child: Center(widthFactor: 1, child: Text(tr('Resend code'), style: hmText(13, w: 600, color: c.primary))),
            ),
          ),
      ]),
      const SizedBox(height: 8),
      Text(tr('No code? Check that this is the number your hostel is registered with. For your safety we don’t say whether a number is registered.'), style: T.xs(context, color: c.text2)),
      const SizedBox(height: 24),
      HmButton(
        label: ok ? tr('Verified') : tr('Verify & continue'),
        icon: ok ? 'check' : null,
        iconSw: 2.6,
        kind: ok ? BtnKind.success : BtnKind.primary,
        block: true,
        loading: _loading,
        loadingLabel: tr('Verifying…'),
        disabled: _otpCode.length < 6 && !ok,
        onTap: ok ? null : _verify,
      ),
      const Spacer(),
    ]);
  }

  Widget _box(int i, HmPalette c, bool ok) {
    final focused = _focusNodes[i].hasFocus;
    final ring = _state == _OtpState.error
        ? HmRing.error
        : ok
            ? HmRing.success
            : focused
                ? HmRing.focus
                : HmRing.none;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 58,
      decoration: hmFieldBox(c, color: c.card, radius: 18, ring: ring),
      alignment: Alignment.center,
      child: TextField(
        controller: _controllers[i],
        focusNode: _focusNodes[i],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        autofillHints: i == 0 ? const [AutofillHints.oneTimeCode] : null,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (v) => _onInput(i, v),
        style: hmText(24, w: 700, color: c.text),
        cursorColor: c.primary,
        decoration: hmBare(InputDecoration(isCollapsed: true, border: InputBorder.none, semanticCounterText: tr('Digit {0}', [i + 1]))),
      ),
    );
  }
}
