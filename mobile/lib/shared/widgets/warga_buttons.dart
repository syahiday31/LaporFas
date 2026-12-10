import 'package:flutter/material.dart';

import '../../app/theme/warga_colors.dart';
import '../../app/theme/warga_text_styles.dart';

/// Tombol utama Modul Warga — lebar penuh, sudut 12 dp.
class WargaPrimaryButton extends StatelessWidget {
  const WargaPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.loadingLabel,
    this.borderRadius = 12,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final String? loadingLabel;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || loading;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: isDisabled ? null : onPressed,
        style:
            ElevatedButton.styleFrom(
              backgroundColor: WargaColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: loading
                  ? WargaColors.primary
                  : WargaColors.surfaceMuted,
              disabledForegroundColor: loading
                  ? Colors.white
                  : WargaColors.textDark.withValues(alpha: 0.5),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ).copyWith(
              overlayColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.pressed)) {
                  return WargaColors.primaryDark;
                }
                return null;
              }),
            ),
        child: loading
            ? loadingLabel == null
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          loadingLabel!,
                          style: WargaTextStyles.button.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    )
            : _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: WargaTextStyles.button.copyWith(color: Colors.white),
          ),
        ],
      );
    }
    return Text(
      label,
      style: WargaTextStyles.button.copyWith(color: Colors.white),
    );
  }
}

/// Tombol sekunder Modul Warga — lebar penuh, border biru, latar putih.
class WargaSecondaryButton extends StatelessWidget {
  const WargaSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.borderRadius = 12,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: WargaColors.surface,
          foregroundColor: WargaColors.primaryDark,
          elevation: 0,
          side: const BorderSide(color: WargaColors.primary, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: WargaTextStyles.button.copyWith(
              color: WargaColors.primaryDark,
            ),
          ),
        ],
      );
    }
    return Text(
      label,
      style: WargaTextStyles.button.copyWith(color: WargaColors.primaryDark),
    );
  }
}
