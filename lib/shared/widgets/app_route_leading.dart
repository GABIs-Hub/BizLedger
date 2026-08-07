import 'package:flutter/material.dart';

/// Shows a back button for pushed routes and a menu button for the root of a
/// drawer-backed section. This keeps secondary screens navigable without
/// removing drawer access from their root entry point.
class AppRouteLeading extends StatelessWidget {
  final bool hasDrawer;

  const AppRouteLeading({super.key, this.hasDrawer = false});

  @override
  Widget build(BuildContext context) {
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    if (canPop) return const BackButton();
    if (!hasDrawer) return const SizedBox.shrink();

    return Builder(
      builder: (context) => IconButton(
        tooltip: 'Open navigation menu',
        icon: const Icon(Icons.menu),
        onPressed: () => Scaffold.of(context).openDrawer(),
      ),
    );
  }
}
