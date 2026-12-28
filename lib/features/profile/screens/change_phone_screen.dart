import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/ui/ui.dart';

/// Changes the number the owner signs in with. The new number must be
/// confirmed with a code first, so a typing mistake can't lock the owner out.
class ChangePhoneScreen extends ConsumerStatefulWidget {
  const ChangePhoneScreen({super.key});

  @override
  ConsumerState<ChangePhoneScreen> createState() => _ChangePhoneScreenState();
}

class _ChangePhoneScreenState extends ConsumerState<ChangePhoneScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  String _channel = 'whatsapp';

  /// The number the code went to.
  String? _sentTo;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _send() {
    final wrong = IndianPhone.validate(_phone.text);
    if (wrong != null) {
      setState(() => _error = wrong);
      return;
    }
    final phone = IndianPhone.e164(_phone.text)!;
    fire(_run(() async {
      await ref.read(profileRepositoryProvider).requestPhoneCode(phone, channel: _channel);
      if (!mounted) return;
      _code.clear();
      setState(() => _sentTo = phone);
      showToast(context, 'Code sent', kind: ToastKind.info);
    }));
  }

  void _confirm() {
    if (_code.text.length != 6) {
      setState(() => _error = 'Enter the 6-digit code');
      return;
    }
    final session = ref.read(sessionControllerProvider.notifier);
    fire(_run(() async {
      final token = await ref.read(profileRepositoryProvider).confirmPhone(_sentTo!, _code.text, channel: _channel);
      await session.replaceToken(token);
      if (mounted) Navigator.of(context).pop(true);
    }));
  }

  @override
  Widget build(BuildContext context) {
    final sent = _sentTo != null;
    return HmScreen(
      title: 'Change mobile number',
      large: false,
      hideTabBar: true,
      sticky: HmButton(
        label: sent ? 'Confirm number' : 'Send code',
        block: true,
        loading: _busy,
        loadingLabel: 'Please wait…',
        onTap: _busy ? null : (sent ? _confirm : _send),
      ),
      children: [
        FormSection(top: 8, label: 'New number', children: [
          HmPhoneField(controller: _phone, enabled: !sent && !_busy, onChanged: (_) => _error == null ? null : setState(() => _error = null)),
          if (!sent)
            HmSegmented<String>(
              options: const [('whatsapp', 'WhatsApp'), ('sms', 'SMS')],
              value: _channel,
              onChanged: (v) => setState(() => _channel = v),
            )
          else ...[
            HmField(
              label: '6-digit code',
              controller: _code,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
              autofocus: true,
              onChanged: (_) => _error == null ? null : setState(() => _error = null),
            ),
            BtnRow(children: [
              HmButton(label: 'Other number', kind: BtnKind.ghost, onTap: _busy ? null : () => setState(() => _sentTo = null)),
              HmButton(label: 'Send again', kind: BtnKind.soft, onTap: _busy ? null : _send),
            ]),
          ],
          if (_error != null) FieldError(_error!),
          const FieldHint('You sign in with this number. After the change your other phones and the website are signed out.'),
        ]),
      ],
    );
  }
}
