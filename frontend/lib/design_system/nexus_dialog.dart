import 'package:flutter/material.dart';
import 'app_styles.dart';
import 'nexus_button.dart';

class NexusDialog {
  NexusDialog._();

  /// Retorna true se confirmou, false/null se cancelou.
  static Future<bool?> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirmar',
    String cancelLabel = 'Cancelar',
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        title: Text(title, style: AppTextStyles.subtitle),
        content: Text(message, style: AppTextStyles.body),
        actions: [
          NexusButton(
            label: cancelLabel,
            type: NexusButtonType.text,
            fullWidth: false,
            onPressed: () => Navigator.pop(ctx, false),
          ),
          NexusButton(
            label: confirmLabel,
            fullWidth: false,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
  }

  /// Aviso simples com um botão "OK".
  static Future<void> info(BuildContext context, {required String title, required String message}) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        title: Text(title, style: AppTextStyles.subtitle),
        content: Text(message, style: AppTextStyles.body),
        actions: [
          NexusButton(label: 'OK', fullWidth: false, onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    );
  }
}
