import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

/// Calm upsell shown in place of a Premium-only parent screen.
class PremiumUpsell extends StatelessWidget {
  const PremiumUpsell({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: HubEmptyState(
        icon: icon,
        title: title,
        message: message,
        actionLabel: 'See Premium',
        actionIcon: Icons.workspace_premium_outlined,
        onAction: () => context.push(Routes.paywall),
      ),
    );
  }
}
