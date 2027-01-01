import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/settlement.dart';
import '../../../shared/ui/ui.dart';
import '../../beds/widgets/fill_bed.dart';
import '../../payments/widgets/money_sheets.dart';
import '../open_money.dart';
import 'tenant_detail_screen.dart';
import '../../../core/l10n/l10n.dart';

/// Checks a tenant out, or confirms the move-out they asked for, and settles
/// the unpaid bills and the deposit on the way. Returns whether it was saved.
Future<bool> checkOutFlow(BuildContext context, {required String bookingId, required String tenantId, required String tenantName, required String roomNumber, bool moveOutRequest = false}) async {
  final container = context.providers;
  final saved = await hmPush<bool>(
        context,
        CheckOutScreen(bookingId: bookingId, tenantId: tenantId, tenantName: tenantName, roomNumber: roomNumber, moveOutRequest: moveOutRequest),
        form: true,
      ) ??
      false;
  if (saved) {
    refreshOccupancy(container);
    container.invalidate(moveOutRequestsProvider);
    container.invalidate(depositsProvider);
  }
  return saved;
}

class CheckOutScreen extends ConsumerStatefulWidget {
  const CheckOutScreen({super.key, required this.bookingId, this.tenantId = '', this.tenantName = '', this.roomNumber = '', this.moveOutRequest = false});
  final String bookingId, tenantId, tenantName, roomNumber;

  /// The tenant asked for this in the tenant app, for the day they chose.
  final bool moveOutRequest;

  @override
  ConsumerState<CheckOutScreen> createState() => _CheckOutScreenState();
}

class _CheckOutScreenState extends ConsumerState<CheckOutScreen> {
  final _reference = TextEditingController();
  StaySettlement? _money;
  Object? _failed;
  String? _choice;
  String _method = 'cash';
  String _refundedOn = isoDay(DateTime.now());
  bool _saving = false;
  String? _error;

  String get _name => widget.tenantName.isNotEmpty ? widget.tenantName : (_money?.tenantName ?? tr('Tenant'));
  String get _room => widget.roomNumber.isNotEmpty ? widget.roomNumber : (_money?.roomNumber ?? '…');
  String get _first => _name.split(' ').first;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _failed = null);
    try {
      final money = await ref.read(bookingRepositoryProvider).settlement(widget.bookingId, moveOutRequest: widget.moveOutRequest);
      if (mounted) setState(() => _money = money);
    } catch (e) {
      if (mounted) setState(() => _failed = e);
    }
  }

  /// The tenant stays until a later day; the money is settled then.
  bool get _later => _money != null && _money!.leavesOn.compareTo(isoDay(DateTime.now())) > 0;
  bool get _decides => _money != null && _money!.isOpen && !_later;

  /// They left and only unpaid bills are open: there is nothing to decide, the
  /// money is recorded on the bill once they pay.
  bool get _onlyWaits => _decides && !_money!.livesHere && _money!.held <= 0;

  void _openTenant() {
    final id = widget.tenantId.isNotEmpty ? widget.tenantId : _money!.tenantId;
    if (id.isEmpty) return;
    Navigator.of(context).pushReplacement(HmPageRoute<bool>(builder: (_) => TenantDetailScreen(tenantId: id)));
  }

  Future<void> _save() async {
    final money = _money!;
    if (_decides && _choice == null) {
      setState(() => _error = tr('Choose what to do with the open money.'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final nav = Navigator.of(context);
    try {
      final message = await ref.read(bookingRepositoryProvider).settle(
            money,
            choice: _choice ?? 'later',
            moveOutRequest: widget.moveOutRequest,
            method: _method,
            refundedOn: _refundedOn,
            reference: _reference.text.trim().isEmpty ? null : _reference.text.trim(),
          );
      if (!mounted) return;
      nav.pop(true);
      if (nav.mounted) showToast(nav.context, message);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.displayMessage);
      if (e.statusCode == 409) {
        _choice = null;
        await _load(); // a payment came in meanwhile: show the new amounts
      }
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// A server from before the settlement page: check out only, then say what is
  /// still open.
  Future<void> _saveWithoutMoney() async {
    setState(() => _saving = true);
    try {
      widget.moveOutRequest ? await ref.read(moveOutRepositoryProvider).approve(widget.bookingId) : await ref.read(bookingRepositoryProvider).checkout(widget.bookingId);
      if (!mounted) return;
      final nav = Navigator.of(context);
      await tellOpenMoney(context, tenantId: widget.tenantId, tenantName: widget.tenantName, roomNumber: widget.roomNumber);
      if (mounted) nav.pop(true);
    } catch (e) {
      if (mounted) showToast(context, friendlyError(e), kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final money = _money;
    final failed = _failed;
    final old = failed is ApiException && failed.statusCode == 404 && failed.code == null;
    return HmScreen(
      title: money != null && !money.livesHere ? tr('Settle money') : (widget.moveOutRequest ? tr('Confirm move-out') : tr('Check out')),
      large: false,
      modal: true,
      hideTabBar: true,
      backLabel: tr('Cancel'),
      sticky: money == null && !old
          ? null
          : _onlyWaits
          ? HmButton(label: tr('Open {0}’s bills', [_first]), block: true, onTap: _openTenant)
          : HmButton(
              label: old
                  ? tr('Check out {0}', [_first])
                  : _later
                      ? tr('Confirm move-out on {0}', [dstr(money!.leavesOn)])
                      : money!.livesHere
                          ? tr('Check out {0}', [_first])
                          : tr('Settle now'),
              block: true,
              loading: _saving,
              loadingLabel: tr('Saving…'),
              onTap: _saving ? null : (old ? _saveWithoutMoney : _save),
            ),
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(4, 8, 4, 12), child: Text(tr('{0} · Room {1}', [_name, _room]), style: hmText(15, w: 700, color: context.c.text))),
        if (old)
          HmCard(child: Text(tr('{0} leaves room {1} today and the bed becomes free.', [_first, _room]), style: T.small(context)))
        else if (failed != null && money == null)
          ErrorCard(what: 'the open money', message: friendlyError(failed), onRetry: _load)
        else if (money == null)
          const SkeletonList(rows: 4, header: false)
        else
          ..._body(context, money),
      ],
    );
  }

  List<Widget> _body(BuildContext context, StaySettlement m) {
    final c = context.c;
    final missing = [
      if (m.monthWithoutBill != null) tr('There is no bill for {0} yet, so rent for that month is not counted here. Record it first if it is owed.', [_month(m.monthWithoutBill!)]),
      if (m.acNotBilled > 0) tr('Some AC units are not on a bill yet.'),
      if (m.paymentsToCheck > 0) tr('{0} sent {1} that you still have to check under Payment verification.', [_first, plural(m.paymentsToCheck, 'payment')]),
      if (m.noDepositRecorded) tr('No deposit is written down for {0}. If you received one, add it under Deposits first.', [_first]),
    ];
    return [
      if (missing.isNotEmpty) ...[
        HmCard(
          border: Border.all(color: c.warning, width: 1.2),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('Please check this first'), style: hmText(15, w: 700, color: c.text)),
            for (final s in missing) Padding(padding: const EdgeInsets.only(top: 6), child: Text('•  $s', style: T.small(context, color: c.text2))),
          ]),
        ),
        const SizedBox(height: 12),
      ],
      HmCard(
        child: KvList([
          (m.livesHere ? tr('Leaves on') : tr('Left on'), dstr(m.leavesOn, year: true)),
          for (final b in m.bills) (tr('{0} · due {1}', [b.period != null ? _month(b.period!) : tr('Bill'), dstr(b.dueDate)]), inr(b.balance)),
          (tr('Unpaid bills'), inr(m.owed)),
          (tr('Deposit held'), inr(m.held)),
          if (m.stillOwed > 0) (tr('{0} owes you', [_first]), inr(m.stillOwed)) else if (m.toReturn > 0) (tr('You give back'), inr(m.toReturn)) else (tr('Open money'), tr('Nothing')),
        ]),
      ),
      if (_later && m.isOpen)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
          child: Text(tr('{0} still lives here until {1}. You settle this money on that day; you get a reminder.', [_first, dstr(m.leavesOn)]), style: T.small(context, color: c.text2)),
        ),
      if (_onlyWaits)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
          child: Text(tr('No deposit is left to pay this from. When {0} pays, record the money on the bill.', [_first]), style: T.small(context, color: c.text2)),
        )
      else if (_decides) ...[
        GroupLabel(tr('What do you want to do with this money?'), margin: const EdgeInsets.fromLTRB(4, 20, 4, 8)),
        HmList(inset: 14, children: [
          if (m.held > 0)
            _option('now', tr('Settle now'), [
              if (m.fromDeposit > 0) tr('{0} of the deposit pays the unpaid bills.', [inr(m.fromDeposit)]),
              if (m.toReturn > 0) tr('You give {0} back to {1}.', [inr(m.toReturn), _first]),
              if (m.stillOwed > 0) tr('{0} stays unpaid.', [inr(m.stillOwed)]),
            ].join(' ')),
          if (m.livesHere)
            _option('later', m.held > 0 ? tr('Settle later') : tr('Check out with this money unpaid'), tr('{0} leaves and the money stays open. You get a reminder.', [_first])),
        ]),
        if (_choice == 'now' && m.toReturn > 0) ...[
          const SizedBox(height: 16),
          PaidBackFields(
            method: _method,
            date: _refundedOn,
            reference: _reference,
            onMethod: (v) => setState(() => _method = v),
            onDate: (v) => setState(() => _refundedOn = v),
          ),
        ],
      ],
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: FieldError(_error!)),
      if (m.livesHere && !_later)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
          child: Text(tr('This ends the stay and frees the bed.'), style: T.xs(context, color: c.text2)),
        ),
    ];
  }

  Widget _option(String value, String title, String text) => HmCheckRow(
        radio: true,
        checked: _choice == value,
        onTap: () => setState(() {
          _choice = value;
          _error = null;
        }),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: hmText(15, w: 600, color: context.c.text)),
          Text(text, style: T.small(context, color: context.c.text2)),
        ]),
      );

  static String _month(String period) {
    final d = DateTime.tryParse('$period-01');
    return d == null ? period : '${kFullMonths[d.month - 1]} ${d.year}';
  }
}
