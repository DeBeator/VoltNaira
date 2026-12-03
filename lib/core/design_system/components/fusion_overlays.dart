import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FusionDialog {
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget content,
    List<Widget>? actions,
  }) {
    final colors = context.fusionColors;
    return showDialog<T>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FusionRadius.sheet),
          side: BorderSide(color: colors.border),
        ),
        title: Text(title, style: FusionTypography.h2(colors)),
        content: content,
        actions: actions,
      ),
    );
  }
}

class FusionBottomSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    String? subtitle,
    required WidgetBuilder builder,
  }) {
    final colors = context.fusionColors;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surfaceElevated,
      shape: RoundedRectangleBorder(borderRadius: FusionRadius.sheetBorder),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: FusionSpacing.s24,
            right: FusionSpacing.s24,
            top: FusionSpacing.s16,
            bottom:
                MediaQuery.of(sheetCtx).viewInsets.bottom + FusionSpacing.s24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.border,
                      borderRadius: FusionRadius.pillBorder,
                    ),
                  ),
                ),
                const SizedBox(height: FusionSpacing.s16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: FusionTypography.h2(colors)),
                          if (subtitle != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: FusionTypography.caption(colors),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetCtx),
                      icon: Icon(Icons.close_rounded, color: colors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: FusionSpacing.s16),
                builder(sheetCtx),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FusionSnackbar {
  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
    bool isSuccess = false,
  }) {
    final colors = context.fusionColors;
    final Color bg = isError
        ? colors.error
        : isSuccess
            ? colors.success
            : FusionPalette.charcoal;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        backgroundColor: bg,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: FusionRadius.mdBorder),
      ),
    );
  }
}

class FusionToast {
  static void show(BuildContext context, String message) {
    FusionSnackbar.show(context, message);
  }
}

class ConfirmationDialog {
  static Future<bool> show({
    required BuildContext context,
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool isDestructive = false,
  }) async {
    final colors = context.fusionColors;
    final result = await FusionDialog.show<bool>(
      context: context,
      title: title,
      content: Text(message, style: FusionTypography.bodySecondary(colors)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(cancelLabel),
        ),
        ElevatedButton(
          style: isDestructive
              ? ElevatedButton.styleFrom(
                  backgroundColor: colors.error,
                  foregroundColor: Colors.white,
                )
              : null,
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    );
    return result ?? false;
  }
}

class PermissionRequestDialog {
  static Future<bool> show({
    required BuildContext context,
    required String title,
    required String message,
    String allowLabel = 'Enable',
    String denyLabel = 'Not now',
  }) async {
    return ConfirmationDialog.show(
      context: context,
      title: title,
      message: message,
      confirmLabel: allowLabel,
      cancelLabel: denyLabel,
    );
  }
}
