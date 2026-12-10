import 'package:material_ui/material_ui.dart';
import 'package:bizledger/core/theme/app_colors.dart';
import 'package:bizledger/core/theme/app_spacing.dart';

enum ButtonType { primary, secondary, destructive }

enum ButtonState { defaultState, pressed, disabled }

/// Shared BizLedger button with semantic variants and explicit states.
class BizLedgerButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final ButtonType type;
  final ButtonState state;
  final IconData? icon;
  final bool expanded;

  const BizLedgerButton({
    super.key,
    required this.label,
    this.onPressed,
    this.type = ButtonType.primary,
    this.state = ButtonState.defaultState,
    this.icon,
    this.expanded = true,
  });

  bool get _isDisabled => state == ButtonState.disabled || onPressed == null;

  @override
  Widget build(BuildContext context) {
    final child = icon == null
        ? Text(label)
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: AppSpacing.space8),
              Text(label),
            ],
          );

    final button = switch (type) {
      ButtonType.primary => ElevatedButton(
        onPressed: _isDisabled ? null : onPressed,
        style: _style(
          backgroundColor: AppColors.actionPrimary,
          pressedColor: AppColors.actionPrimaryPressed,
          foregroundColor: AppColors.surfaceBase,
        ),
        child: child,
      ),
      ButtonType.secondary => OutlinedButton(
        onPressed: _isDisabled ? null : onPressed,
        style: _style(
          backgroundColor: AppColors.surfaceBase,
          pressedColor: AppColors.softTeal,
          foregroundColor: AppColors.actionPrimary,
          borderColor: AppColors.actionPrimary,
        ),
        child: child,
      ),
      ButtonType.destructive => ElevatedButton(
        onPressed: _isDisabled ? null : onPressed,
        style: _style(
          backgroundColor: AppColors.actionDanger,
          pressedColor: AppColors.actionDangerPressed,
          foregroundColor: AppColors.surfaceBase,
        ),
        child: child,
      ),
    };

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }

  ButtonStyle _style({
    required Color backgroundColor,
    required Color pressedColor,
    required Color foregroundColor,
    Color? borderColor,
  }) {
    final isPressed = state == ButtonState.pressed;

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (_isDisabled) return backgroundColor.withValues(alpha: 0.40);
        if (isPressed || states.contains(WidgetState.pressed)) {
          return pressedColor;
        }
        return backgroundColor;
      }),
      foregroundColor: WidgetStatePropertyAll(foregroundColor),
      side: borderColor == null
          ? null
          : WidgetStatePropertyAll(BorderSide(color: borderColor, width: 1.5)),
      elevation: const WidgetStatePropertyAll(0),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: AppSpacing.space24,
          vertical: AppSpacing.space16,
        ),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textStyle: WidgetStatePropertyAll(
        const TextStyle(
          fontSize: 16,
          height: 24 / 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
