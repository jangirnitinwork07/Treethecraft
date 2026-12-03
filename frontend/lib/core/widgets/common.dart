import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Small rounded pill for statuses (Available / Sold / Pending / Shipped ...).
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color, required this.background});

  final String label;
  final Color color;
  final Color background;

  factory StatusChip.forStatus(String status, {String? label}) {
    final (fg, bg) = statusColors(status);
    return StatusChip(label: label ?? _title(status), color: fg, background: bg);
  }

  static String _title(String s) {
    final t = s.replaceAll('_', ' ');
    return t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label, style: AppText.label(size: 12, color: color)),
        ],
      ),
    );
  }
}

/// Colour pair (foreground, background) for any status value in the app.
(Color, Color) statusColors(String status) {
  switch (status) {
    case 'available':
    case 'delivered':
    case 'completed':
    case 'paid':
      return (AppColors.sage, AppColors.sageSoft);
    case 'sold':
    case 'cancelled':
      return (AppColors.charcoal, AppColors.linen);
    case 'shipped':
    case 'in_progress':
      return (AppColors.ochre, AppColors.ochreSoft);
    case 'pending':
    case 'new':
    default:
      return (AppColors.terracotta, AppColors.terracottaSoft);
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.padding = 64});
  final double padding;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(vertical: padding),
        child: const Center(child: CircularProgressIndicator()),
      );
}

class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  factory MessageView.error(String message, {VoidCallback? onRetry}) => MessageView(
        icon: Icons.cloud_off_outlined,
        title: 'Something went wrong',
        message: message,
        actionLabel: onRetry == null ? null : 'Try again',
        onAction: onRetry,
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: AppColors.muted),
              const SizedBox(height: 16),
              Text(title, textAlign: TextAlign.center, style: AppText.headline(size: 26)),
              if (message != null) ...[
                const SizedBox(height: 8),
                Text(message!, textAlign: TextAlign.center, style: AppText.body(color: AppColors.muted)),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 20),
                OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// White rounded panel used for forms and summaries.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(24)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, this.overline, required this.title, this.subtitle});

  final String? overline;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (overline != null) ...[
          Text(overline!.toUpperCase(), style: AppText.overline()),
          const SizedBox(height: 8),
        ],
        Text(title, style: AppText.headline(size: MediaQuery.sizeOf(context).width < 600 ? 30 : 38)),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(subtitle!, style: AppText.body(color: AppColors.muted)),
        ],
      ],
    );
  }
}

void showMessage(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? AppColors.error : AppColors.charcoal,
    ));
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.paper,
      title: Text(title, style: AppText.headline(size: 24)),
      content: Text(message, style: AppText.body()),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(
          style: destructive ? FilledButton.styleFrom(backgroundColor: AppColors.error) : null,
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
