import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milk_app/core/providers/ledger_providers.dart';
import 'package:milk_app/core/theme/app_theme.dart';
import 'package:milk_app/core/utils/formatters.dart';
import 'package:milk_app/core/widgets/common_widgets.dart';
import 'package:milk_app/data/database/database_providers.dart';
import 'package:milk_app/data/database/milk_database.dart';
import 'package:milk_app/features/reports/data/report_providers.dart';
import 'package:milk_app/l10n/app_localizations.dart';

/// Vendors that were archived. Their history is intact; they can be brought
/// back or, after confirmation, deleted for good.
class ArchivedVendorsScreen extends ConsumerWidget {
  const ArchivedVendorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final vendors = ref.watch(archivedVendorsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(strings.archivedVendors)),
      body: vendors.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            ErrorState(onRetry: () => ref.invalidate(archivedVendorsProvider)),
        data: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.inventory_2_outlined,
              title: strings.noArchivedVendors,
              message: strings.archivedVendorsHint,
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                child: Text(
                  strings.archivedVendorsHint,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Card(
                child: Column(
                  children: [
                    for (var index = 0; index < items.length; index++) ...[
                      if (index > 0) const Divider(height: 1, indent: 68),
                      _ArchivedVendorTile(
                        key: ValueKey(items[index].id),
                        vendor: items[index],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ArchivedVendorTile extends ConsumerWidget {
  const _ArchivedVendorTile({super.key, required this.vendor});

  final Vendor vendor;

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final strings = AppLocalizations.of(context)!;
    try {
      await ref.read(vendorRepositoryProvider).restoreVendor(vendor.id);
      if (context.mounted) {
        showAppSnackBar(context, strings.vendorRestored);
      }
    } catch (error, stackTrace) {
      reportUiError(error, stackTrace, 'restore vendor');
      if (context.mounted) {
        showAppSnackBar(context, strings.errorOccurred);
      }
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final strings = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: strings.deleteVendor,
      message: strings.deleteVendorQuestion(vendor.name),
      confirmLabel: strings.deletePermanently,
      destructive: true,
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    try {
      await ref.read(vendorRepositoryProvider).deleteVendor(vendor.id);
      if (context.mounted) {
        showAppSnackBar(context, strings.vendorDeleted);
      }
    } catch (error, stackTrace) {
      reportUiError(error, stackTrace, 'delete archived vendor');
      if (context.mounted) {
        showAppSnackBar(context, strings.errorOccurred);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final balance = ref.watch(vendorBalanceProvider(vendor.id)).value;

    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      leading: VendorAvatar(name: vendor.name, radius: 20),
      title: Text(
        vendor.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: balance == null || balance == 0
          ? null
          : Text(
              '${balance > 0 ? strings.balance : strings.advance} '
              '${formatMoney(balance.abs(), strings.localeName)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.balanceColor(context, balance),
              ),
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(
            onPressed: () => _restore(context, ref),
            child: Text(strings.restoreVendor),
          ),
          IconButton(
            tooltip: strings.deletePermanently,
            onPressed: () => _delete(context, ref),
            icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
          ),
        ],
      ),
    );
  }
}
