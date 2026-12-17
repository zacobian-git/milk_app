import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milk_app/core/utils/formatters.dart';
import 'package:milk_app/core/widgets/common_widgets.dart';
import 'package:milk_app/data/database/database_providers.dart';
import 'package:milk_app/domain/utils/ledger_dates.dart';
import 'package:milk_app/data/database/milk_database.dart';
import 'package:milk_app/data/repositories/vendor_repository.dart';
import 'package:milk_app/features/payments/application/upi_payment.dart';
import 'package:milk_app/features/settings/application/app_settings_provider.dart';
import 'package:milk_app/features/settings/application/reminder_actions.dart';
import 'package:milk_app/features/vendors/presentation/vendor_list_screen.dart'
    show milkTypeLabel;
import 'package:milk_app/l10n/app_localizations.dart';

class VendorFormScreen extends ConsumerStatefulWidget {
  const VendorFormScreen({super.key, this.vendorId});

  final int? vendorId;

  @override
  ConsumerState<VendorFormScreen> createState() => _VendorFormScreenState();
}

class _VendorFormScreenState extends ConsumerState<VendorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _upiController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _rateController = TextEditingController(text: '70');
  final _openingController = TextEditingController(text: '0');
  final _timeController = TextEditingController();
  final _notesController = TextEditingController();
  String _milkType = 'cow';
  bool _saving = false;
  bool _filled = false;

  /// When the first rate starts for a new vendor. Defaults to the start of
  /// this month so earlier days of the month can still be recorded.
  DateTime _rateStart = monthStart(DateTime.now());
  late final Future<Vendor?> _vendorFuture;

  @override
  void initState() {
    super.initState();
    _vendorFuture = widget.vendorId == null
        ? Future.value(null)
        : ref.read(vendorRepositoryProvider).getVendor(widget.vendorId!);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _upiController.dispose();
    _quantityController.dispose();
    _rateController.dispose();
    _openingController.dispose();
    _timeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Copies the saved vendor into the fields once. Checking a flag rather
  /// than the name field keeps a rebuild from overwriting the person's edits.
  void _fill(Vendor? vendor) {
    if (vendor == null || _filled) {
      return;
    }
    _filled = true;
    _nameController.text = vendor.name;
    _phoneController.text = vendor.phone ?? '';
    _upiController.text = vendor.upiId ?? '';
    _quantityController.text = formatLitres(vendor.defaultQtyMl);
    final opening = vendor.openingBalancePaise;
    _openingController.text = opening % 100 == 0
        ? '${opening ~/ 100}'
        : '${opening ~/ 100}.${(opening % 100).toString().padLeft(2, '0')}';
    _timeController.text = vendor.deliveryTime ?? '';
    _notesController.text = vendor.notes ?? '';
    _milkType = vendor.milkType;
  }

  Future<void> _save(VendorRepository repository, Vendor? existing) async {
    final strings = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final quantityMl = parseLitresToMl(_quantityController.text);
    final openingBalancePaise = parseRupeesToPaise(_openingController.text);
    final ratePaise = parseRupeesToPaise(_rateController.text);
    if (quantityMl == null || quantityMl <= 0) {
      showAppSnackBar(context, strings.invalidQuantity);
      return;
    }
    if (openingBalancePaise == null ||
        (existing == null && (ratePaise == null || ratePaise <= 0))) {
      showAppSnackBar(context, strings.invalidAmount);
      return;
    }

    setState(() => _saving = true);
    try {
      if (existing == null) {
        await repository.addVendorWithRate(
          name: _nameController.text,
          milkType: _milkType,
          defaultQtyMl: quantityMl,
          ratePerLitrePaise: ratePaise!,
          effectiveFrom: _rateStart,
          phone: _optional(_phoneController.text),
          upiId: _upiId,
          deliveryTime: _optional(_timeController.text),
          notes: _optional(_notesController.text),
          openingBalancePaise: openingBalancePaise,
        );
        await scheduleReminderAfterEntryChange(
          ref: ref,
          settings: ref.read(appSettingsProvider).value,
          strings: strings,
        );
      } else {
        await repository.updateVendor(
          existing.copyWith(
            name: _nameController.text.trim(),
            phone: Value(_optional(_phoneController.text)),
            upiId: Value(_upiId),
            milkType: _milkType,
            defaultQtyMl: quantityMl,
            deliveryTime: Value(_optional(_timeController.text)),
            notes: Value(_optional(_notesController.text)),
            openingBalancePaise: openingBalancePaise,
          ),
        );
      }
      if (mounted) {
        showAppSnackBar(context, strings.vendorSaved);
        context.pop();
      }
    } catch (error, stackTrace) {
      reportUiError(error, stackTrace, 'vendor form');
      if (mounted) {
        showAppSnackBar(context, strings.errorOccurred);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  String? _optional(String value) => value.trim().isEmpty ? null : value.trim();

  String? get _upiId {
    final value = normalizeUpiId(_upiController.text);
    return value.isEmpty ? null : value;
  }

  Future<void> _pickRateStart() async {
    final today = dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _rateStart.isAfter(today) ? today : _rateStart,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (selected != null && mounted) {
      setState(() => _rateStart = dateOnly(selected));
    }
  }

  Future<void> _pickTime() async {
    final parts = _timeController.text.split(':');
    final initial = parts.length == 2
        ? TimeOfDay(
            hour: int.tryParse(parts[0]) ?? 7,
            minute: int.tryParse(parts[1]) ?? 0,
          )
        : const TimeOfDay(hour: 7, minute: 0);
    final selected = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (selected != null) {
      _timeController.text =
          '${selected.hour.toString().padLeft(2, '0')}:'
          '${selected.minute.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final repository = ref.read(vendorRepositoryProvider);
    return FutureBuilder<Vendor?>(
      future: _vendorFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text(strings.editVendor)),
            body: Center(child: Text(strings.errorOccurred)),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(title: Text(strings.vendorDetails)),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final existing = snapshot.data;
        if (widget.vendorId != null && existing == null) {
          return Scaffold(
            appBar: AppBar(title: Text(strings.vendorDetails)),
            body: Center(child: Text(strings.errorOccurred)),
          );
        }
        _fill(existing);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              existing == null ? strings.addVendor : strings.editVendor,
            ),
          ),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _textField(
                    controller: _nameController,
                    label: strings.vendorName,
                    hint: strings.vendorNameHint,
                    required: true,
                  ),
                  _textField(
                    controller: _phoneController,
                    label: strings.phoneNumber,
                    keyboardType: TextInputType.phone,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextFormField(
                      controller: _upiController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: InputDecoration(
                        labelText: strings.upiId,
                        hintText: strings.upiIdHint,
                        helperText: strings.upiIdHelper,
                        prefixIcon: const Icon(Icons.qr_code_2_rounded),
                      ),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        return text.isEmpty || isValidUpiId(text)
                            ? null
                            : strings.invalidUpiId;
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                    child: Text(
                      strings.milkType,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final type in const [
                          'cow',
                          'buffalo',
                          'mixed',
                          'other',
                        ])
                          ChoiceChip(
                            label: Text(milkTypeLabel(strings, type)),
                            selected: _milkType == type,
                            onSelected: (_) => setState(() => _milkType = type),
                          ),
                      ],
                    ),
                  ),
                  _textField(
                    controller: _quantityController,
                    label: '${strings.defaultQuantity} (${strings.litreUnit})',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    required: true,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                    ],
                  ),
                  if (existing == null)
                    _textField(
                      controller: _rateController,
                      label: '${strings.ratePerLitre} (₹)',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      required: true,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                      ],
                    ),
                  if (existing == null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: _pickRateStart,
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: strings.supplyStartDate,
                            helperText: strings.supplyStartDateHint,
                            prefixIcon: const Icon(Icons.event_outlined),
                          ),
                          child: Text(
                            formatDate(_rateStart, strings.localeName),
                          ),
                        ),
                      ),
                    ),
                  _textField(
                    controller: _openingController,
                    label: '${strings.openingBalance} (₹)',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextFormField(
                      controller: _timeController,
                      readOnly: true,
                      onTap: _pickTime,
                      decoration: InputDecoration(
                        labelText: strings.deliveryTime,
                        hintText: strings.notSet,
                        prefixIcon: const Icon(Icons.schedule_rounded),
                        suffixIcon: ValueListenableBuilder(
                          valueListenable: _timeController,
                          builder: (context, value, child) => value.text.isEmpty
                              ? const SizedBox.shrink()
                              : IconButton(
                                  tooltip: strings.clear,
                                  onPressed: _timeController.clear,
                                  icon: const Icon(Icons.close_rounded),
                                ),
                        ),
                      ),
                    ),
                  ),
                  _textField(
                    controller: _notesController,
                    label: strings.notes,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _saving
                        ? null
                        : () => _save(repository, existing),
                    icon: _saving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(strings.save),
                  ),
                  if (existing != null) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () =>
                          context.push('/vendor/${existing.id}/rates'),
                      icon: const Icon(Icons.price_change_outlined),
                      label: Text(strings.rateHistory),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    String? hint,
    bool required = false,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label, hintText: hint),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      validator: required
          ? (value) => value == null || value.trim().isEmpty
                ? AppLocalizations.of(context)!.requiredField
                : null
          : null,
    ),
  );
}
