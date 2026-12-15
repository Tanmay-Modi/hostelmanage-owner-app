import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/kyc_document.dart';
import '../../../data/models/payment.dart';
import '../../../data/models/tenant.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/avatar_circle.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/icon_tile.dart';
import '../../../shared/widgets/segmented_control.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/utils/error_message.dart';
import '../../invoices/screens/create_invoice_screen.dart';
import '../../kyc/screens/kyc_detail_screen.dart';
import '../../payments/screens/record_payment_screen.dart';
import '../../../shared/utils/iterable_extensions.dart';
import 'add_edit_tenant_screen.dart';

final _tenantDetailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(tenantRepositoryProvider).get(id);
});

class TenantDetailScreen extends ConsumerStatefulWidget {
  const TenantDetailScreen({super.key, required this.tenantId});

  final String tenantId;

  @override
  ConsumerState<TenantDetailScreen> createState() => _TenantDetailScreenState();
}

class _TenantDetailScreenState extends ConsumerState<TenantDetailScreen> {
  String _tab = 'overview';

  Future<void> _call(String? phone) async {
    if (phone == null) return;
    await launchUrl(Uri.parse('tel:$phone'));
  }

  Future<void> _whatsapp(String? phone) async {
    if (phone == null) return;
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    await launchUrl(Uri.parse('https://wa.me/$digits'), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final tenantAsync = ref.watch(_tenantDetailProvider(widget.tenantId));
    final paymentsAsync = ref.watch(paymentsProvider);
    final kycDocsAsync = ref.watch(kycDocumentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tenant'),
        actions: [
          tenantAsync.maybeWhen(
            data: (tenant) => IconButton(
              icon: const Icon(LucideIcons.pencil),
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => AddEditTenantScreen(tenant: tenant)))
                  .then((_) => ref.invalidate(_tenantDetailProvider(widget.tenantId))),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: tenantAsync.when(
        data: (tenant) {
          final payments = paymentsAsync.maybeWhen(data: (l) => l, orElse: () => const <Payment>[])
              .where((p) => p.tenantId == tenant.id)
              .toList()
            ..sort((a, b) => b.dueDate.compareTo(a.dueDate));
          final latestPayment = payments.isEmpty ? null : payments.first;
          final kycDoc = kycDocsAsync.maybeWhen(
            data: (l) => l.where((d) => d.tenantId == tenant.id).firstOrNullSafe(),
            orElse: () => null,
          );
          final kycVerified = tenant.kycStatus == 'verified';

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Center(
                child: Column(
                  children: [
                    AvatarCircle(name: tenant.name, size: 72),
                    const SizedBox(height: AppSpacing.sm),
                    Text(tenant.name, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24)),
                    const SizedBox(height: 2),
                    Text(
                      tenant.activeBooking != null ? 'Room ${tenant.activeBooking!.roomNumber}' : 'No active room',
                      style: TextStyle(color: context.colors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        StatusChip(label: tenant.isActive ? 'Active' : 'Inactive', color: tenant.isActive ? context.colors.success : context.colors.textSecondary),
                        StatusChip(
                          label: kycVerified ? 'KYC Verified' : 'KYC Incomplete',
                          color: kycVerified ? context.colors.success : context.colors.warning,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(child: _ActionButton(icon: LucideIcons.phone, label: 'Call', onTap: () => _call(tenant.phone))),
                  Expanded(child: _ActionButton(icon: LucideIcons.message_circle, label: 'WhatsApp', onTap: () => _whatsapp(tenant.phone))),
                  if (tenant.activeBooking != null)
                    Expanded(
                      child: _ActionButton(
                        icon: LucideIcons.wallet,
                        label: 'Payment',
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => RecordPaymentScreen(
                            bookingId: tenant.activeBooking!.id,
                            tenantName: tenant.name,
                            suggestedAmount: tenant.activeBooking!.monthlyRent,
                          ),
                        )),
                      ),
                    ),
                  if (tenant.activeBooking != null)
                    Expanded(
                      child: _ActionButton(
                        icon: LucideIcons.receipt,
                        label: 'Invoice',
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => CreateInvoiceScreen(
                            bookingId: tenant.activeBooking!.id,
                            tenantName: tenant.name,
                            suggestedAmount: tenant.activeBooking!.monthlyRent,
                          ),
                        )),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              SegmentedControl(
                options: const [
                  SegmentedOption(label: 'Overview', value: 'overview'),
                  SegmentedOption(label: 'Payments', value: 'payments'),
                  SegmentedOption(label: 'Documents', value: 'docs'),
                ],
                selected: _tab,
                onChanged: (v) => setState(() => _tab = v),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_tab == 'overview') ..._overviewTab(tenant, latestPayment),
              if (_tab == 'payments') ..._paymentsTab(context, payments),
              if (_tab == 'docs') ..._docsTab(context, kycDoc),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(friendlyErrorMessage(error, 'Could not load tenant.'))),
      ),
    );
  }

  List<Widget> _overviewTab(Tenant tenant, Payment? latestPayment) {
    final colors = context.colors;
    return [
      _SectionCard(
        title: 'Rent',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (latestPayment != null) ...[
              Text(
                latestPayment.status == 'paid' ? 'Last paid' : 'Outstanding',
                style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              Text(
                '₹${latestPayment.amount.toStringAsFixed(0)}',
                style: kTabularNums.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: latestPayment.status == 'overdue' ? colors.danger : colors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text('Due ${latestPayment.dueDate}', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
            ] else
              Text('No payment records yet.', style: TextStyle(color: colors.textSecondary)),
          ],
        ),
      ),
      if (tenant.activeBooking != null)
        _SectionCard(
          title: 'Stay',
          child: Column(
            children: [
              _kv('Room', tenant.activeBooking!.roomNumber),
              _kv('Monthly Rent', '₹${tenant.activeBooking!.monthlyRent.toStringAsFixed(0)}'),
              _kv('Checked In', tenant.activeBooking!.checkIn),
            ],
          ),
        ),
      _SectionCard(
        title: 'Personal',
        child: Column(
          children: [
            _kv('Email', tenant.email),
            if (tenant.phone != null) _kv('Mobile', tenant.phone!),
            if (tenant.dateOfBirth != null) _kv('Date of Birth', tenant.dateOfBirth!),
            if (tenant.idProofType != null) _kv('ID Proof', '${tenant.idProofType}${tenant.idProofNumber != null ? ' · ${tenant.idProofNumber}' : ''}'),
            if (tenant.permanentAddress != null) _kv('Address', tenant.permanentAddress!),
          ],
        ),
      ),
      if (tenant.emergencyContactName != null || tenant.emergencyContactPhone != null)
        _SectionCard(
          title: 'Emergency Contact',
          child: Row(
            children: [
              const IconTile(icon: LucideIcons.user, tileColor: TileColor.slate),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tenant.emergencyContactName ?? '—', style: const TextStyle(fontWeight: FontWeight.w700)),
                    if (tenant.emergencyContactPhone != null)
                      Text(tenant.emergencyContactPhone!, style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              if (tenant.emergencyContactPhone != null)
                IconButton(icon: const Icon(LucideIcons.phone), onPressed: () => _call(tenant.emergencyContactPhone)),
            ],
          ),
        ),
    ];
  }

  List<Widget> _paymentsTab(BuildContext context, List<Payment> payments) {
    if (payments.isEmpty) {
      return const [EmptyState(icon: LucideIcons.wallet, message: 'No payment history yet.')];
    }
    final totalPaid = payments.where((p) => p.status == 'paid').fold<double>(0, (s, p) => s + p.amount);
    final colors = context.colors;
    return [
      _SectionCard(
        title: 'Summary',
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Paid', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                Text('₹${totalPaid.toStringAsFixed(0)}', style: kTabularNums.copyWith(fontSize: 20, fontWeight: FontWeight.w800)),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Payments', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                Text('${payments.length}', style: kTabularNums.copyWith(fontSize: 20, fontWeight: FontWeight.w800)),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      for (final payment in payments)
        AppListCard(
          leading: IconTile(icon: LucideIcons.wallet, tileColor: TileColor.green),
          title: '₹${payment.amount.toStringAsFixed(0)} · ${payment.billingPeriod ?? ''}',
          subtitle: 'Due ${payment.dueDate}${payment.paidAt != null ? ' · Paid ${payment.paidAt}' : ''}',
          trailing: StatusChip(label: payment.statusLabel, color: statusColor(context, payment.status)),
        ),
    ];
  }

  List<Widget> _docsTab(BuildContext context, KycDocument? kycDoc) {
    if (kycDoc == null) {
      return const [EmptyState(icon: LucideIcons.file_check, message: 'No KYC documents on record yet.')];
    }
    return [
      AppListCard(
        leading: IconTile(
          icon: LucideIcons.file_check,
          tileColor: kycDoc.overallStatus == 'verified' ? TileColor.green : TileColor.amber,
        ),
        title: 'KYC Documents',
        subtitle: kycDoc.overallStatus.replaceAll('_', ' '),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => KycDetailScreen(documentId: kycDoc.id))),
      ),
    ];
  }

  Widget _kv(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(key, style: TextStyle(color: context.colors.textSecondary)),
          Flexible(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: context.colors.primarySoft, shape: BoxShape.circle),
              child: Icon(icon, color: context.colors.primary, size: 20),
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: context.shadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}
