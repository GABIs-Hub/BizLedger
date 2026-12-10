import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/core/providers/settings_provider.dart';
import 'package:bizledger/shared/widgets/app_route_leading.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final businessName = ref.watch(businessNameProvider);
    final creditSalesEnabled = ref.watch(creditSalesEnabledProvider);
    final amountsHidden = ref.watch(privacyModeProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Profile'),
        leading: const AppRouteLeading(hasDrawer: true),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Business identity card — teal gradient, matching the
          // Dashboard/Drawer header so Profile feels like the same app.
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryTeal, AppTheme.darkTeal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.store,
                    color: AppTheme.primaryTeal,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        businessName,
                        style: AppTheme.brandFont(
                          fontSize: 20,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap edit to update your business name',
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: Colors.white),
                  onPressed: () =>
                      _showEditNameDialog(context, ref, businessName),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const _SectionLabel(title: 'Business Profile'),
          _ProfileTile(
            icon: Icons.storefront_outlined,
            title: 'Business Name',
            subtitle: businessName,
            onTap: () => _showEditNameDialog(context, ref, businessName),
          ),

          const SizedBox(height: 24),
          const _SectionLabel(title: 'Security'),
          const _ProfileTile(
            icon: Icons.dark_mode_outlined,
            title: 'Dark theme',
            subtitle: 'Coming in a future update',
            enabled: false,
          ),
          const _ProfileTile(
            icon: Icons.lock_outline,
            title: 'Change Password',
            subtitle: 'Requires account sign-in — coming soon',
            enabled: false,
          ),

          const SizedBox(height: 24),
          const _SectionLabel(title: 'Payment'),
          _ProfileTile(
            icon: Icons.credit_card_outlined,
            title: 'Credit sales',
            subtitle: creditSalesEnabled
                ? 'On: customers can buy now and pay later'
                : 'Off: Credit is locked when making a sale',
            trailing: Switch(
              value: creditSalesEnabled,
              onChanged: (value) => ref
                  .read(creditSalesEnabledProvider.notifier)
                  .setEnabled(value),
            ),
            onTap: () => ref
                .read(creditSalesEnabledProvider.notifier)
                .setEnabled(!creditSalesEnabled),
          ),

          const SizedBox(height: 24),
          const _SectionLabel(title: 'Privacy'),
          _ProfileTile(
            icon: Icons.visibility_off_outlined,
            title: 'Hide amounts',
            subtitle: amountsHidden
                ? 'On: money totals and records are blurred'
                : 'Off: blur totals when others can see your screen',
            trailing: Switch(
              value: amountsHidden,
              onChanged: (value) =>
                  ref.read(privacyModeProvider.notifier).setHidden(value),
            ),
            onTap: () => ref.read(privacyModeProvider.notifier).toggle(),
          ),

          const SizedBox(height: 24),
          const _SectionLabel(title: 'Data'),
          const _ProfileTile(
            icon: Icons.cloud_sync_outlined,
            title: 'Cloud Sync',
            subtitle: 'Not connected — offline-only for now',
            enabled: false,
          ),

          const SizedBox(height: 24),
          Center(
            child: Text(
              'BizLedger v1.0.0',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Future<void> _showEditNameDialog(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) async {
    final controller = TextEditingController(text: currentName);
    final formKey = GlobalKey<FormState>();

    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Edit Business Name',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Business name'),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Business name cannot be empty';
              }
              if (val.trim().length < 2) {
                return 'Name must be at least 2 characters';
              }
              return null;
            },
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryTeal,
            ),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, controller.text.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newName != null && newName != currentName && context.mounted) {
      await ref.read(businessNameProvider.notifier).updateName(newName);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Business name updated'),
            backgroundColor: AppTheme.primaryTeal,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;
  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool enabled;

  /// Replaces the default chevron, e.g. with a Switch.
  final Widget? trailing;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.enabled = true,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
          title: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          trailing:
              trailing ??
              (enabled ? const Icon(Icons.chevron_right, size: 20) : null),
          onTap: enabled ? onTap : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}