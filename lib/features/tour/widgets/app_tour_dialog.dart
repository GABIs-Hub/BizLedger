// lib/features/tour/widgets/app_tour_dialog.dart
import 'package:material_ui/material_ui.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/features/tour/models/tour_step.dart';

/// Shows the tour as a pop-up and completes when it is closed, however that
/// happened (Skip, Get started, or the Android back button).
///
/// `barrierDismissible: false` because a stray tap outside the card would
/// otherwise throw the tour away halfway through.
Future<void> showAppTour(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const AppTourDialog(),
  );
}

/// A pop-up that steps through [steps]: swipe or use Next/Back, Skip at any
/// point before the last card.
class AppTourDialog extends StatefulWidget {
  const AppTourDialog({super.key, this.steps = appTourSteps});

  /// Overridable so tests can use short, predictable content.
  final List<TourStep> steps;

  @override
  State<AppTourDialog> createState() => _AppTourDialogState();
}

class _AppTourDialogState extends State<AppTourDialog> {
  final _controller = PageController();
  int _index = 0;

  bool get _isFirst => _index == 0;
  bool get _isLast => _index == widget.steps.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _move(int delta) {
    _controller.animateToPage(
      _index + delta,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  void _close() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    // A PageView needs a fixed height. Tie it to the screen (leaving room for
    // the header, dots and buttons) so the card fits small phones, and let
    // each page scroll inside it if text is enlarged.
    final pageHeight = (MediaQuery.sizeOf(context).height - 260).clamp(
      200.0,
      400.0,
    );

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 48,
                child: Row(
                  children: [
                    Text(
                      'Step ${_index + 1} of ${widget.steps.length}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppTheme.secondaryText,
                      ),
                    ),
                    const Spacer(),
                    // Hidden on the last card, where "Get started" ends it.
                    if (!_isLast)
                      TextButton(onPressed: _close, child: const Text('Skip')),
                  ],
                ),
              ),
              SizedBox(
                height: pageHeight,
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.steps.length,
                  onPageChanged: (page) => setState(() => _index = page),
                  itemBuilder: (context, page) =>
                      _TourPage(step: widget.steps[page]),
                ),
              ),
              const SizedBox(height: 8),
              // The "Step x of y" text already tells screen readers where
              // they are, so the dots are purely visual.
              ExcludeSemantics(
                child: _Dots(count: widget.steps.length, index: _index),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (!_isFirst) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _move(-1),
                        child: const Text('Back'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLast ? _close : () => _move(1),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryTeal,
                      ),
                      child: Text(_isLast ? 'Get started' : 'Next'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TourPage extends StatelessWidget {
  const _TourPage({required this.step});

  final TourStep step;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppTheme.primaryTeal.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(step.icon, size: 44, color: AppTheme.primaryTeal),
          ),
          const SizedBox(height: 20),
          Text(
            step.title,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryText,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            step.body,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(color: AppTheme.secondaryText),
          ),
          if (step.highlights.isNotEmpty) ...[
            const SizedBox(height: 16),
            for (final highlight in step.highlights)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.check_circle_outline,
                        size: 18,
                        color: AppTheme.primaryTeal,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        highlight,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppTheme.primaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 20 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == index ? AppTheme.primaryTeal : AppTheme.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}