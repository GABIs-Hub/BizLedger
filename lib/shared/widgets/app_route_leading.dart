import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/navigation/shell_navigation.dart';

/// Shows a back button for pushed routes and a menu button for the first
/// screen of a tab. This keeps secondary screens navigable without
/// removing drawer access from their entry point.
///
/// The menu button opens the SHELL's drawer through a key. It cannot use
/// `Scaffold.of(context)`: every screen has its own Scaffold, so that call
/// would find the screen's drawer-less Scaffold instead of the shell's.
class AppRouteLeading extends ConsumerWidget {
  final bool hasDrawer;

  const AppRouteLeading({super.key, this.hasDrawer = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    if (canPop) return const BackButton();
    if (!hasDrawer) return const SizedBox.shrink();

    return IconButton(
      tooltip: 'Open navigation menu',
      icon: const Icon(Icons.menu),
      onPressed: () => ref.openShellDrawer(),
    );
  }
}
