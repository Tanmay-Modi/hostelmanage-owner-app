import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/network/api_exception.dart';
import '../../../data/models/room.dart';
import '../../../shared/ui/ui.dart';
import '../widgets/bed_icon.dart';
import '../../../core/l10n/l10n.dart';

Map<String, String> get roomTypes => {'single': tr('Single'), 'double': tr('Double'), 'triple': tr('Triple'), 'dormitory': tr('Dormitory')};

class RoomFormResult {
  const RoomFormResult({
    required this.roomNumber,
    required this.type,
    required this.monthlyRent,
    required this.securityDeposit,
    this.floor,
    this.description,
    this.isAc = false,
  });

  final String roomNumber;
  final String type;
  final double monthlyRent;
  final double securityDeposit;
  final int? floor;
  final String? description;
  final bool isAc;
}

/// Pushes the prototype's `roomForm` screen. [onSubmit] saves the entered
/// values; the form stays open with a loading button while it runs, shows the
/// API's message if it fails (so nothing typed is lost) and closes on success.
/// Resolves to true when the room was saved, false if the user backed out.
Future<bool> showRoomFormDialog(BuildContext context, {Room? existing, required Future<void> Function(RoomFormResult values) onSubmit}) async {
  final saved = await Navigator.of(context).push<bool>(
    HmPageRoute(builder: (_) => _RoomFormScreen(existing: existing, onSubmit: onSubmit), hideTabBar: true),
  );
  return saved ?? false;
}

class _RoomFormScreen extends StatefulWidget {
  const _RoomFormScreen({this.existing, required this.onSubmit});

  final Room? existing;
  final Future<void> Function(RoomFormResult values) onSubmit;

  @override
  State<_RoomFormScreen> createState() => _RoomFormScreenState();
}

class _RoomFormScreenState extends State<_RoomFormScreen> {
  late final _numberController = TextEditingController(text: widget.existing?.roomNumber ?? '');
  late final _rentController = TextEditingController(text: widget.existing?.monthlyRent.toStringAsFixed(0) ?? '');
  late final _depositController = TextEditingController(text: widget.existing?.securityDeposit?.toStringAsFixed(0) ?? '');
  late final _floorController = TextEditingController(text: widget.existing?.floor?.toString() ?? '');
  late final _descriptionController = TextEditingController(text: widget.existing?.description ?? '');
  late String _type = roomTypes.containsKey(widget.existing?.type)
      ? widget.existing!.type
      : widget.existing?.type == 'sharing'
          ? 'double'
          : 'single';
  late bool _isAc = widget.existing?.isAc ?? false;
  String? _err;
  String? _bad;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_numberController, _rentController, _depositController, _floorController, _descriptionController]) {
      c.dispose();
    }
    super.dispose();
  }

  int get _beds => switch (_type) { 'single' => 1, 'double' => 2, 'triple' => 3, _ => 4 };

  Future<void> _save() async {
    if (_saving) return; // a second tap while the request is in flight
    FocusScope.of(context).unfocus();
    final num = _numberController.text.trim();
    final rent = double.tryParse(_rentController.text) ?? 0;
    String? err;
    String? bad;
    if (num.isEmpty) {
      err = tr('Enter a room number');
      bad = 'num';
    } else if (!(rent > 0)) {
      err = tr('Enter the rent per bed');
      bad = 'rent';
    }
    if (err != null) {
      setState(() {
        _err = err;
        _bad = bad;
      });
      return;
    }
    setState(() {
      _saving = true;
      _err = _bad = null;
    });
    try {
      await widget.onSubmit(RoomFormResult(
        roomNumber: num,
        type: _type,
        monthlyRent: rent,
        securityDeposit: double.tryParse(_depositController.text) ?? 0,
        floor: int.tryParse(_floorController.text),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        isAc: _isAc,
      ));
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _err = e.displayMessage;
        _bad = _fieldFor(e);
      });
      showToast(context, e.displayMessage, kind: ToastKind.error);
    } catch (e) {
      if (!mounted) return;
      setState(() => _err = friendlyError(e));
      showToast(context, friendlyError(e), kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Which field an API error points at, to outline it.
  String? _fieldFor(ApiException e) {
    final keys = e.fieldErrors?.keys.map((k) => k.toLowerCase()) ?? const <String>[];
    if (e.code == 'ROOM_NUMBER_DUPLICATE' || keys.any((k) => k.contains('roomnumber'))) return 'num';
    if (keys.any((k) => k.contains('monthlyrent'))) return 'rent';
    if (keys.any((k) => k.contains('floor'))) return 'floor';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.existing;
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return HmScreen(
      title: r == null ? tr('Add room') : tr('Edit room {0}', [r.roomNumber]),
      modal: r == null,
      sticky: HmButton(label: r == null ? tr('Add room') : tr('Save room'), block: true, loading: _saving, loadingLabel: tr('Saving…'), onTap: _saving ? null : _save),
      children: [
        FormSection(label: tr('Basics'), top: 4, children: [
          FieldGrid(
            left: HmField(label: tr('Room number *'), hint: 'e.g. 109', controller: _numberController, error: _bad == 'num', onChanged: (_) => setState(() => _bad = _err = null)),
            right: HmField(label: tr('Floor'), hint: 'e.g. 1', controller: _floorController, keyboardType: TextInputType.number, inputFormatters: digits, error: _bad == 'floor', onChanged: (_) => setState(() => _bad = _err = null)),
          ),
        ]),
        FormSection(label: tr('Sharing'), children: [
          HmSegmented<String>(options: [for (final e in roomTypes.entries) (e.key, e.value)], value: _type, onChanged: (v) => setState(() => _type = v)),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < _beds; i++) ...[if (i > 0) const SizedBox(width: 6), const BedDot(status: 'available', size: 40, radius: 12)],
          ]),
        ]),
        FormSection(label: tr('Pricing'), children: [
          HmField(label: tr('Rent per bed / month *'), hint: '6500', icon: 'rupee', controller: _rentController, keyboardType: TextInputType.number, inputFormatters: digits, error: _bad == 'rent', onChanged: (_) => setState(() => _bad = _err = null)),
          HmField(label: tr('Security deposit'), hint: '0', icon: 'rupee', controller: _depositController, keyboardType: TextInputType.number, inputFormatters: digits),
          if (r != null) FieldHint(tr('Existing tenants keep their current rent.')),
        ]),
        FormSection(label: tr('Features'), children: [
          HmList(children: [
            ToggleRow(icon: 'snow', tone: Tone.blue, title: tr('Air-conditioned'), value: _isAc, onChanged: (v) => setState(() => _isAc = v)),
          ]),
          HmField(label: tr('Description (optional)'), hint: tr('e.g. Corner room, balcony'), controller: _descriptionController, maxLines: 3, minLines: 2),
        ]),
        if (_err != null) Padding(padding: const EdgeInsets.only(top: 12), child: FieldError(_err!)),
      ],
    );
  }
}
