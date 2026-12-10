// lib/features/tour/models/tour_step.dart
import 'package:material_ui/material_ui.dart';

/// One card of the first-run tour.
class TourStep {
  const TourStep({
    required this.icon,
    required this.title,
    required this.body,
    this.highlights = const [],
  });

  final IconData icon;
  final String title;
  final String body;

  /// Short points shown under the body, one per line.
  final List<String> highlights;
}

/// What the tour says. This is data, not layout: to reword a step, add one,
/// or reorder them, edit this list and nothing else.
///
/// Every label mentioned here ("New Sale", "Customer Debts", "Inventory",
/// "Help & Support") must match what the app actually shows. If you rename
/// something in the UI, update it here too.
const List<TourStep> appTourSteps = [
  TourStep(
    icon: Icons.waving_hand_outlined,
    title: 'Welcome to BizLedger',
    body:
        'Here is a quick tour of the main parts of the app. It takes about '
        'half a minute, and you can replay it any time from Help & Support.',
  ),
  TourStep(
    icon: Icons.point_of_sale,
    title: 'Make a sale',
    body: 'Open the Sales tab and tap New Sale.',
    highlights: [
      'Tap products to add them to the cart',
      'Choose Cash, Transfer or Credit',
      'Stock and profit update automatically',
    ],
  ),
  TourStep(
    icon: Icons.dashboard_outlined,
    title: 'See your day at a glance',
    body: 'The Dashboard tab shows how the business is doing today.',
    highlights: [
      'Today\'s revenue, sales and profit',
      'Unpaid debts and products running low',
      'Tap the eye to hide amounts from onlookers',
      'Pull down to refresh',
    ],
  ),
  TourStep(
    icon: Icons.menu,
    title: 'Find everything in the menu',
    body:
        'Tap the menu button at the top left, or swipe in from the left '
        'edge of the screen.',
    highlights: [
      'Inventory: your products and stock',
      'Reports, Expenses and Customer Debts',
      'The bar at the bottom always takes you back',
    ],
  ),
  TourStep(
    icon: Icons.notifications_active_outlined,
    title: 'Stay on top of money and stock',
    body: 'A few things worth knowing early on.',
    highlights: [
      'Customer Debts: record part payments, or mark a debt paid',
      'The bell in Inventory lists products that need restocking',
      'Tap any expense to see its details, edit or delete it',
    ],
  ),
  TourStep(
    icon: Icons.check_circle_outline,
    title: 'You\'re all set',
    body:
        'Start with a sale, or add your products in Inventory. To see this '
        'tour again, open the menu and choose Help & Support.',
  ),
];