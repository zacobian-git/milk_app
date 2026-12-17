import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milk_app/core/providers/ledger_providers.dart';
import 'package:milk_app/core/theme/app_theme.dart';
import 'package:milk_app/core/utils/formatters.dart';
import 'package:milk_app/core/widgets/common_widgets.dart';
import 'package:milk_app/data/database/database_providers.dart';
import 'package:milk_app/data/database/milk_database.dart';
import 'package:milk_app/domain/billing/billing_calculator.dart';
import 'package:milk_app/domain/models/ledger_enums.dart';
import 'package:milk_app/domain/utils/ledger_dates.dart';
import 'package:milk_app/features/payments/application/upi_payment.dart';
import 'package:milk_app/features/payments/data/payments_provider.dart';
import 'package:milk_app/features/reports/data/report_providers.dart';
import 'package:milk_app/l10n/app_localizations.dart';

class PaymentsScreen extends ConsumerWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final vendors = ref.watch(activeVendorsProvider);
    final vendorList = vendors.value ?? const <Vendor>[];
    final selectedVendor = vendorList.isEmpty
        ? null
        : resolveSelectedVendor(
            vendorList,
            ref.watch(selectedVendorIdProvider),
          );

    return Scaffold(
      appBar: AppBar(title: Text(strings.tabPayments)),
      body: vendors.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            ErrorState(onRetry: () => ref.invalidate(activeVendorsProvider)),
        data: (items) {
          if (items.isEmpty || selectedVendor == null) {
            return EmptyState(
              icon: Icons.payments_rounded,
              title: strings.noVendors,
              message: strings.addFirstVendor,
              actionLabel: strings.addVendor,
              actionIcon: Icons.person_add_alt_1,
              onAction: () => context.push('/vendor/new'),
            );
          }
          final vendor = selectedVendor;
          final payments = ref.watch(allVendorPaymentsProvider);
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _VendorDropdown(vendors: items, selected: vendor),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: _BalanceHeader(
                    vendor: vendor,
                    onPayFull: (amount) => showPaymentEditor(
                      context,
                      ref,
                      vendorId: vendor.id,
                      initialAmountPaise: amount,
                    ),
                    onPayUpi: (amount) => showPaymentEditor(
                      context,
                      ref,
                      vendorId: vendor.id,
                      initialAmountPaise: amount,
                      initialMode: PaymentMode.upi,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader(strings.paymentHistory),
                ),
              ),
              ...payments.when(
                loading: () => <Widget>[
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
                error: (error, stackTrace) => <Widget>[
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorState(
                      onRetry: () => ref.invalidate(allVendorPaymentsProvider),
                    ),
                  ),
                ],
                data: (list) => list.isEmpty
                    ? <Widget>[
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: EmptyState(
                            icon: Icons.receipt_long_rounded,
                            title: strings.noPayments,
                          ),
                        ),
                      ]
                    : _paymentSlivers(context, ref, list),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 96)),
            ],
          );
        },
      ),
      floatingActionButton: selectedVendor == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () =>
                  showPaymentEditor(context, ref, vendorId: selectedVendor.id),
              icon: const Icon(Icons.add_rounded),
              label: Text(strings.addPayment),
            ),
    );
  }

  List<Widget> _paymentSlivers(
    BuildContext context,
    WidgetRef ref,
    List<({Payment payment, Vendor vendor})> payments,
  ) {
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.separated(
          itemCount: payments.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final item = payments[index];
            return _PaymentTile(
              key: ValueKey(item.payment.id),
              payment: item.payment,
              vendor: item.vendor,
              onTap: () => showPaymentEditor(
                context,
                ref,
                vendorId: item.payment.vendorId,
                payment: item.payment,
              ),
              onDelete: () => _deletePayment(context, ref, item.payment),
            );
          },
        ),
      ),
    ];
  }

  Future<void> _deletePayment(
    BuildContext context,
    WidgetRef ref,
    Payment payment,
  ) async {
    final strings = AppLocalizations.of(context)!;
    final repository = ref.read(paymentRepositoryProvider);
    try {
      await repository.deletePayment(payment.id);
      HapticFeedback.mediumImpact();
      if (context.mounted) {
        showAppSnackBar(
          context,
          strings.paymentDeleted,
          actionLabel: strings.undo,
          onAction: () => unawaited(
            repository
                .restorePayment(payment)
                .then<void>((_) {})
                .catchError(
                  (Object error, StackTrace stackTrace) =>
                      reportUiError(error, stackTrace, 'restore payment'),
                ),
          ),
        );
      }
    } catch (error, stackTrace) {
      reportUiError(error, stackTrace, 'delete payment');
      if (context.mounted) {
        showAppSnackBar(context, strings.errorOccurred);
      }
    }
  }
}

class _VendorDropdown extends ConsumerWidget {
  const _VendorDropdown({required this.vendors, required this.selected});

  final List<Vendor> vendors;
  final Vendor selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: InputDecorator(
        decoration: InputDecoration(labelText: strings.selectVendor),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: selected.id,
            isExpanded: true,
            items: [
              for (final vendor in vendors)
                DropdownMenuItem(
                  value: vendor.id,
                  child: Text(
                    vendor.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (vendorId) {
              if (vendorId != null) {
                ref.read(selectedVendorIdProvider.notifier).select(vendorId);
              }
            },
          ),
        ),
      ),
    );
  }
}

/// Opens the payment editor. The balance shown in quick actions is read from
/// the already-cached ledger, so this opens instantly.
Future<void> showPaymentEditor(
  BuildContext context,
  WidgetRef ref, {
  required int vendorId,
  Payment? payment,
  int? initialAmountPaise,
  PaymentMode? initialMode,
}) async {
  final balance = ref.read(vendorBalanceProvider(vendorId)).value ?? 0;
  // The sheet closes with the message to show, or null if nothing was saved.
  final message = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => Material(
      child: PaymentEditorSheet(
        vendorId: vendorId,
        existing: payment,
        fullBalancePaise: balance,
        initialAmountPaise: initialAmountPaise,
        initialMode: initialMode,
      ),
    ),
  );
  if (message != null && context.mounted) {
    showAppSnackBar(context, message);
  }
}

class _BalanceHeader extends ConsumerWidget {
  const _BalanceHeader({
    required this.vendor,
    required this.onPayFull,
    required this.onPayUpi,
  });

  final Vendor vendor;
  final ValueChanged<int> onPayFull;
  final ValueChanged<int> onPayUpi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = strings.localeName;
    final balance = ref.watch(vendorBalanceProvider(vendor.id)).value;
    final now = DateTime.now();
    final report = ref
        .watch(
          monthlyReportProvider((
            vendorId: vendor.id,
            year: now.year,
            month: now.month,
          )),
        )
        .value;
    final isDue = (balance ?? 0) > 0;
    final canPayUpi =
        vendor.upiId != null && ref.watch(upiLauncherProvider).isSupported;
    final accent = AppTheme.balanceColor(context, balance ?? 0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (balance ?? 0) < 0 ? strings.advance : strings.balance,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: kShortAnimation,
                        child: Text(
                          balance == null
                              ? '—'
                              : formatMoney(balance.abs(), locale),
                          key: ValueKey(balance),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (report != null)
                  Expanded(
                    child: StatTile(
                      label: strings.paymentsThisMonth,
                      value: formatMoney(report.summary.paidPaise, locale),
                    ),
                  ),
              ],
            ),
            if (isDue) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => onPayFull(balance!),
                      icon: const Icon(Icons.done_all_rounded),
                      label: Text(
                        strings.payFullBalance,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  if (canPayUpi) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => onPayUpi(balance!),
                        icon: const Icon(Icons.send_to_mobile_outlined),
                        label: Text(
                          strings.payWithUpi,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    super.key,
    required this.payment,
    required this.vendor,
    required this.onTap,
    required this.onDelete,
  });

  final Payment payment;
  final Vendor vendor;
  final VoidCallback onTap;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = strings.localeName;
    final details = [
      vendor.name,
      formatDate(payment.date, locale),
      paymentModeLabel(strings, payment.mode),
      if (payment.note?.isNotEmpty ?? false) payment.note!,
    ].join(' · ');

    return Dismissible(
      key: ValueKey('payment-${payment.id}'),
      direction: DismissDirection.endToStart,
      // Delete first, then let the row animate away once the list updates.
      confirmDismiss: (_) async {
        await onDelete();
        return true;
      },
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
      ),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
          onTap: onTap,
          leading: CircleAvatar(
            backgroundColor: colors.secondaryContainer,
            foregroundColor: colors.onSecondaryContainer,
            child: Icon(paymentModeIcon(payment.mode), size: 20),
          ),
          title: Text(
            formatMoney(payment.amountPaise, locale),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(details, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: IconButton(
            tooltip: strings.delete,
            onPressed: () async {
              final confirmed = await showConfirmDialog(
                context,
                title: strings.delete,
                message: strings.deletePaymentQuestion,
                confirmLabel: strings.delete,
                destructive: true,
              );
              if (confirmed) {
                await onDelete();
              }
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ),
      ),
    );
  }
}

class PaymentEditorSheet extends ConsumerStatefulWidget {
  const PaymentEditorSheet({
    super.key,
    required this.vendorId,
    required this.fullBalancePaise,
    this.existing,
    this.initialAmountPaise,
    this.initialMode,
  });

  final int vendorId;
  final int fullBalancePaise;
  final Payment? existing;
  final int? initialAmountPaise;

  /// Payment mode to start with for a new payment; cash when not given.
  final PaymentMode? initialMode;

  @override
  ConsumerState<PaymentEditorSheet> createState() => _PaymentEditorSheetState();
}

class _PaymentEditorSheetState extends ConsumerState<PaymentEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late int _selectedVendorId = widget.existing?.vendorId ?? widget.vendorId;
  late final TextEditingController _amountController = TextEditingController(
    text: switch ((widget.existing, widget.initialAmountPaise)) {
      (final Payment payment, _) => _amountInput(payment.amountPaise),
      (null, final int amount) when amount > 0 => _amountInput(amount),
      _ => '',
    },
  );
  late final TextEditingController _noteController = TextEditingController(
    text: widget.existing?.note ?? '',
  );
  late DateTime _date = widget.existing?.date ?? dateOnly(DateTime.now());
  late PaymentMode _mode =
      widget.existing?.mode ?? widget.initialMode ?? PaymentMode.cash;
  bool _saving = false;

  /// Shown in the sheet when a UPI payment could not be completed.
  String? _upiProblem;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _setAmount(int amountPaise) {
    HapticFeedback.selectionClick();
    final text = _amountInput(amountPaise);
    _amountController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = strings.localeName;
    final vendors = ref.watch(activeVendorsProvider).value ?? const <Vendor>[];
    final selectedBalance =
        ref.watch(vendorBalanceProvider(_selectedVendorId)).value ??
        (_selectedVendorId == widget.vendorId ? widget.fullBalancePaise : 0);
    Vendor? selectedVendor;
    for (final vendor in vendors) {
      if (vendor.id == _selectedVendorId) {
        selectedVendor = vendor;
      }
    }
    // Paying through a UPI app is offered for new UPI payments on Android.
    final upiFlow =
        widget.existing == null &&
        _mode == PaymentMode.upi &&
        selectedVendor != null &&
        ref.watch(upiLauncherProvider).isSupported;
    final upiId = selectedVendor?.upiId;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null ? strings.addPayment : strings.edit,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              if (widget.existing == null) ...[
                InputDecorator(
                  decoration: InputDecoration(labelText: strings.selectVendor),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: _selectedVendorId,
                      isExpanded: true,
                      items: [
                        for (final vendor in vendors)
                          DropdownMenuItem(
                            value: vendor.id,
                            child: Text(
                              vendor.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: _saving
                          ? null
                          : (vendorId) {
                              if (vendorId != null) {
                                setState(() => _selectedVendorId = vendorId);
                              }
                            },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _amountController,
                autofocus:
                    widget.existing == null &&
                    widget.initialAmountPaise == null,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.,₹]')),
                ],
                decoration: InputDecoration(
                  labelText: strings.paymentAmount,
                  prefixText: '₹ ',
                ),
                validator: (value) {
                  final amount = parseRupeesToPaise(value ?? '');
                  return amount == null || amount == 0
                      ? strings.invalidAmount
                      : null;
                },
              ),
              if (widget.existing == null) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (selectedBalance > 0)
                      ActionChip(
                        avatar: const Icon(Icons.done_all_rounded, size: 18),
                        label: Text(
                          '${strings.payFullBalance} · '
                          '${formatMoney(selectedBalance, locale)}',
                        ),
                        onPressed: () => _setAmount(selectedBalance),
                      ),
                    for (final amount in [50000, 100000, 200000])
                      ActionChip(
                        label: Text(formatMoney(amount, locale)),
                        onPressed: () => _setAmount(amount),
                      ),
                    for (final amount in [50000, 100000])
                      ActionChip(
                        label: Text(
                          strings.addAdvanceAmount(formatMoney(amount, locale)),
                        ),
                        onPressed: () => _setAmount(
                          paymentAmountForAdditionalAdvancePaise(
                            balancePaise: selectedBalance,
                            additionalAdvancePaise: amount,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  strings.advancePaymentHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Text(strings.paymentMode, style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final mode in PaymentMode.values)
                    ChoiceChip(
                      avatar: Icon(paymentModeIcon(mode), size: 18),
                      label: Text(paymentModeLabel(strings, mode)),
                      selected: _mode == mode,
                      showCheckmark: false,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _mode = mode;
                          _upiProblem = null;
                        });
                      },
                    ),
                ],
              ),
              if (upiFlow && upiId == null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _UpiNotice(
                    message: strings.upiMissingId(selectedVendor.name),
                    actionLabel: strings.addUpiId,
                    onAction: () {
                      final vendorId = selectedVendor!.id;
                      final router = GoRouter.of(context);
                      Navigator.pop(context);
                      router.push('/vendor/$vendorId/edit');
                    },
                  ),
                ),
              if (_upiProblem != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _UpiNotice(message: _upiProblem!, isError: true),
                ),
              const SizedBox(height: 12),
              // A UPI payment is sent now, so its date is always today.
              if (!(upiFlow && upiId != null))
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: const Icon(Icons.event_rounded),
                  title: Text(strings.paymentDate),
                  subtitle: Text(formatDate(_date, locale)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _pickDate,
                ),
              const SizedBox(height: 4),
              TextFormField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: strings.paymentNote,
                  prefixIcon: const Icon(Icons.sticky_note_2_outlined),
                ),
              ),
              const SizedBox(height: 20),
              if (upiFlow && upiId != null) ...[
                ValueListenableBuilder(
                  valueListenable: _amountController,
                  builder: (context, value, child) {
                    final amount = parseRupeesToPaise(value.text);
                    return FilledButton.icon(
                      onPressed: _saving
                          ? null
                          : () => _payWithUpi(selectedVendor!, upiId),
                      icon: _saving
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send_to_mobile_outlined),
                      label: Text(
                        amount == null || amount <= 0
                            ? strings.payWithUpi
                            : strings.payWithUpiApp(
                                formatMoney(amount, locale),
                              ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: _saving ? null : _save,
                  child: Text(strings.justRecordPayment),
                ),
              ] else
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(strings.save),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (selected != null) {
      setState(() => _date = dateOnly(selected));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final strings = AppLocalizations.of(context)!;
    final amount = parseRupeesToPaise(_amountController.text);
    if (amount == null || amount <= 0) {
      return;
    }
    setState(() => _saving = true);
    try {
      final repository = ref.read(paymentRepositoryProvider);
      final existing = widget.existing;
      if (existing == null) {
        await repository.addPayment(
          vendorId: _selectedVendorId,
          date: _date,
          amountPaise: amount,
          mode: _mode,
          note: _optionalNote,
        );
      } else {
        await repository.updatePayment(
          existing.copyWith(
            date: dateOnly(_date),
            amountPaise: amount,
            mode: _mode,
            note: Value(_optionalNote),
          ),
        );
      }
      HapticFeedback.lightImpact();
      if (mounted) {
        Navigator.pop(context, strings.paymentSaved);
      }
    } catch (error, stackTrace) {
      reportUiError(error, stackTrace, 'save payment');
      if (mounted) {
        showAppSnackBar(context, strings.errorOccurred);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  /// Opens a UPI app with the payment filled in. The payment is saved on its
  /// own when the app reports success; when the app reports nothing, the
  /// person is asked whether the money went.
  Future<void> _payWithUpi(Vendor vendor, String upiId) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final strings = AppLocalizations.of(context)!;
    final amount = parseRupeesToPaise(_amountController.text);
    if (amount == null || amount <= 0) {
      return;
    }
    setState(() {
      _saving = true;
      _upiProblem = null;
    });
    final reference = 'DH${DateTime.now().millisecondsSinceEpoch}';
    UpiPaymentResult result;
    try {
      result = await ref
          .read(upiLauncherProvider)
          .pay(
            buildUpiPaymentUri(
              upiId: upiId,
              payeeName: vendor.name,
              amountPaise: amount,
              note: 'Milk payment',
              reference: reference,
            ),
            reference: reference,
            chooserTitle: strings.payWithUpi,
          );
    } catch (error, stackTrace) {
      reportUiError(error, stackTrace, 'open UPI app');
      if (mounted) {
        setState(() {
          _saving = false;
          _upiProblem = strings.upiOpenError;
        });
      }
      return;
    }
    if (!mounted) {
      return;
    }

    switch (result.outcome) {
      case UpiOutcome.noApp:
      case UpiOutcome.failure:
        setState(() {
          _saving = false;
          _upiProblem = result.outcome == UpiOutcome.noApp
              ? strings.upiNoApp
              : strings.upiFailed;
        });
        return;
      case UpiOutcome.unknown:
        final paid = await showConfirmDialog(
          context,
          title: strings.upiConfirmTitle,
          message: strings.upiConfirmMessage(
            formatMoney(amount, strings.localeName),
            vendor.name,
          ),
          confirmLabel: strings.upiYesPaid,
        );
        if (!mounted) {
          return;
        }
        if (!paid) {
          setState(() {
            _saving = false;
            _upiProblem = strings.upiNotSaved;
          });
          return;
        }
      case UpiOutcome.success:
        break;
    }

    final notes = [
      ?_optionalNote,
      if (result.transactionId != null)
        strings.upiReference(result.transactionId!),
    ];
    try {
      await ref
          .read(paymentRepositoryProvider)
          .addPayment(
            vendorId: vendor.id,
            date: DateTime.now(),
            amountPaise: amount,
            mode: PaymentMode.upi,
            note: notes.isEmpty ? null : notes.join(' · '),
          );
      HapticFeedback.lightImpact();
      if (mounted) {
        Navigator.pop(
          context,
          result.outcome == UpiOutcome.success
              ? strings.upiSavedAuto
              : strings.paymentSaved,
        );
      }
    } catch (error, stackTrace) {
      reportUiError(error, stackTrace, 'save UPI payment');
      if (mounted) {
        setState(() {
          _saving = false;
          _upiProblem = strings.errorOccurred;
        });
      }
    }
  }

  String? get _optionalNote =>
      _noteController.text.trim().isEmpty ? null : _noteController.text.trim();

  static String _amountInput(int amountPaise) {
    final rupees = amountPaise ~/ 100;
    final paise = amountPaise % 100;
    return paise == 0
        ? '$rupees'
        : '$rupees.${paise.toString().padLeft(2, '0')}';
  }
}

/// A short message inside the payment sheet, with an optional action.
class _UpiNotice extends StatelessWidget {
  const _UpiNotice({
    required this.message,
    this.actionLabel,
    this.onAction,
    this.isError = false,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = isError ? colors.onErrorContainer : colors.onSurface;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: isError ? colors.errorContainer : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline_rounded : Icons.info_outline_rounded,
            size: 20,
            color: foreground,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(color: foreground),
            ),
          ),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}
