import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'buttons.dart';

/// Bottom sheet styled for the current theme (28px top radius, no shadow).
Future<T?> showHubSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  final theme = Theme.of(context);
  final hub = HubTheme.of(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    backgroundColor: hub.isKids ? hub.surfaceDark : hub.surface,
    barrierColor: hub.scrim,
    elevation: 0,
    useSafeArea: true,
    builder: (ctx) => Theme(
      data: theme,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: hub.edge,
            right: hub.edge,
            top: HubSpace.sm,
            bottom: MediaQuery.viewInsetsOf(ctx).bottom + HubSpace.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: HubSpace.md),
                  decoration: BoxDecoration(
                    color: hub.track,
                    borderRadius: BorderRadius.circular(HubRadius.pill),
                  ),
                ),
              ),
              Flexible(child: builder(ctx)),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Confirmation dialog in the current theme. Returns true on confirm.
Future<bool> showHubConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  bool destructive = false,
  IconData? icon,
}) async {
  final theme = Theme.of(context);
  final hub = HubTheme.of(context);
  final ok = await showDialog<bool>(
    context: context,
    barrierColor: hub.scrim,
    builder: (ctx) => Theme(
      data: theme,
      child: HubDialog(
        icon:
            icon ??
            (destructive
                ? Icons.delete_outline_rounded
                : Icons.help_outline_rounded),
        alert: destructive,
        title: title,
        message: message,
        actions: [
          PillButton(
            label: cancelLabel,
            variant: PillVariant.secondary,
            expand: true,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          PillButton(
            label: confirmLabel,
            variant: destructive ? PillVariant.alert : PillVariant.primary,
            expand: true,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    ),
  );
  return ok ?? false;
}

/// Dialog body used by [showHubConfirm] and other themed dialogs.
class HubDialog extends StatelessWidget {
  const HubDialog({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.alert = false,
    this.actions = const [],
    this.child,
  });

  final String title;
  final String? message;
  final IconData? icon;
  final bool alert;
  final List<Widget> actions;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Dialog(
      backgroundColor: hub.surface,
      elevation: 0,
      insetPadding: const EdgeInsets.all(HubSpace.lg),
      shape: RoundedRectangleBorder(borderRadius: hub.cardBorderRadius),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(HubSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: alert ? hub.alertSoft : hub.surfaceAlt,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: alert ? hub.alertInk : hub.ink),
              ),
              const SizedBox(height: HubSpace.md),
            ],
            Text(title, style: hub.text.heading),
            if (message != null) ...[
              const SizedBox(height: HubSpace.xs),
              Text(message!, style: hub.text.bodyMuted),
            ],
            if (child != null) ...[const SizedBox(height: HubSpace.md), child!],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: HubSpace.lg),
              Row(
                children: [
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(width: HubSpace.xs),
                    Expanded(child: actions[i]),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Themed snackbar message.
void showHubToast(BuildContext context, String message, {bool alert = false}) {
  final hub = HubTheme.of(context);
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: hub.text.body.copyWith(
            color: alert ? hub.alertInk : hub.onSurfaceDark,
          ),
        ),
        backgroundColor: alert ? hub.alertSoft : hub.surfaceDark,
      ),
    );
}
