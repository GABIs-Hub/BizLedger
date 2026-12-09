// lib/features/help/screens/help_support_screen.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/features/help/models/support_contact.dart';
import 'package:bizledger/features/help/providers/email_launcher_provider.dart';
import 'package:bizledger/features/tour/widgets/app_tour_dialog.dart';
import 'package:bizledger/shared/widgets/app_route_leading.dart';

/// One question and its answer.
class _Faq {
  const _Faq(this.question, this.answer);

  final String question;
  final String answer;
}

/// The FAQ list. Like the tour, this is plain data: edit the text here.
/// Each answer must describe what the app really does. If you change a
/// screen, update the matching answer.
const List<_Faq> _faqs = [
  _Faq(
    'How do I record a sale?',
    'Open the Sales tab and tap New Sale. Tap products to add them to the '
        'cart, choose Cash, Transfer or Credit, then complete the sale. Stock '
        'and profit update automatically.',
  ),
  _Faq(
    'How do I sell on credit?',
    'Choose Credit when making a sale and enter the customer\'s name. You can '
        'also record a part payment up front. The amount still owed appears '
        'under Customer Debts.\n\nIf Credit is locked, turn it on in '
        'Profile → Payment → Credit sales.',
  ),
  _Faq(
    'How do I record a part payment on a debt?',
    'Open Customer Debts and tap Part payment on the customer\'s card, or tap '
        'the card to see the full payment history. When a customer settles '
        'everything, tap Mark as Paid. You get a few seconds to undo it.',
  ),
  _Faq(
    'I entered a payment by mistake. Can I fix it?',
    'Yes. Open the debt and tap the bin icon beside that payment. The '
        'balance owed goes back up. A debt that has payments cannot be '
        'deleted, so remove the mistaken payment first if you need to.',
  ),
  _Faq(
    'What does "low stock" mean?',
    'Every product has an alert level. When its quantity reaches that level '
        'it shows as low stock, and at zero it shows as out of stock. The bell '
        'at the top of Inventory lists everything that needs restocking.',
  ),
  _Faq(
    'How do I edit, delete or filter expenses?',
    'Open Expenses and tap an expense to see its details, then choose Edit or '
        'Delete. Use the filter icon at the top to narrow the list by date or '
        'category.',
  ),
  _Faq(
    'How do I hide my amounts?',
    'Tap the eye icon at the top of the Dashboard, or switch on Profile → '
        'Privacy → Hide amounts. Money totals and records are then blurred on '
        'the Dashboard, Sales, Expenses, Debts and Reports. Prices you need '
        'to make a sale stay visible.',
  ),
  _Faq(
    'How do I change my business name?',
    'Open the Profile tab and tap the edit icon in the header.',
  ),
  _Faq(
    'Where is my data stored?',
    'On this phone. Cloud backup and sync are planned but not available yet, '
        'so uninstalling the app or clearing its data erases your records.',
  ),
];

/// Replay the tour, answers to common questions, ways to reach us, and a
/// short About.
class HelpSupportScreen extends ConsumerWidget {
  const HelpSupportScreen({super.key});

  /// Opens [uri] in the owner's mail app. If there is no mail app, or it
  /// can't be opened, copy the address instead so the owner is never stuck.
  Future<void> _compose(BuildContext context, WidgetRef ref, Uri uri) async {
    // Taken before awaiting, while this screen is certainly still mounted.
    final messenger = ScaffoldMessenger.of(context);
    final opened = await ref.read(emailLauncherProvider)(uri);
    if (opened) return;

    await Clipboard.setData(const ClipboardData(text: SupportContact.email));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'No email app found. ${SupportContact.email} was copied, so you '
            'can paste it into your email app.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _copyAddress(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(const ClipboardData(text: SupportContact.email));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Email address copied'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
        leading: const AppRouteLeading(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(
                Icons.play_circle_outline,
                color: AppTheme.primaryTeal,
                size: 32,
              ),
              title: const Text('Take the tour'),
              subtitle: const Text('A 30-second walk through the app'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showAppTour(context),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Frequently asked questions',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (final faq in _faqs)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                title: Text(
                  faq.question,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    faq.answer,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppTheme.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'Contact us',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.mail_outline,
                    color: AppTheme.primaryTeal,
                  ),
                  title: const Text('Email support'),
                  subtitle: const Text(SupportContact.email),
                  trailing: IconButton(
                    tooltip: 'Copy email address',
                    icon: const Icon(Icons.copy_outlined),
                    onPressed: () => _copyAddress(context),
                  ),
                  onTap: () => _compose(context, ref, SupportContact.supportUri()),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.rate_review_outlined,
                    color: AppTheme.primaryTeal,
                  ),
                  title: const Text('Send feedback'),
                  subtitle: const Text('Tell us what to improve'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      _compose(context, ref, SupportContact.feedbackUri()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'About',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BizLedger',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryTeal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sales, stock, expenses and customer debts in one place, '
                    'built for small businesses. Your records stay on this '
                    'phone and the app works without internet.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppTheme.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}