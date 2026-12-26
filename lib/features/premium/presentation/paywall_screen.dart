import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../../auth/presentation/widgets/glow_frame.dart';

const _benefits = [
  (
    Icons.all_inclusive_rounded,
    'Unlimited videos',
    'Free keeps up to ${FreeTierLimits.maxVideos}.',
  ),
  (
    Icons.face_retouching_natural_rounded,
    'Child profiles',
    'Separate favourites and history for each child.',
  ),
  (
    Icons.bedtime_outlined,
    'Schedules and bedtime',
    'Kids Mode only opens in the hours you choose.',
  ),
  (Icons.category_outlined, 'Your own categories', 'Group videos your way.'),
  (
    Icons.insights_outlined,
    'Watch reports',
    'See what was watched, by day and category.',
  ),
];

/// Premium (Theme B). Reached only from parent screens behind the PIN.
/// Honest by design: store prices, renewal and cancellation stated next to
/// each plan, no pre-selected upsell, no countdowns, a neutral "Not now".
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  String? _selected;

  void _close() => context.canPop() ? context.pop() : context.go(Routes.parent);

  @override
  Widget build(BuildContext context) {
    final billing = ref.watch(billingStateProvider);
    final b = billing.valueOrNull;

    final List<Widget> body;
    if (billing.isLoading && b == null ||
        (b?.loading ?? false) &&
            (b?.products.isEmpty ?? true) &&
            (b?.storeAvailable ?? true)) {
      body = [
        const SizedBox(
          height: 160,
          child: HubLoadingState(label: 'Loading plans'),
        ),
      ];
    } else if (billing.hasError && b == null) {
      body = [
        HubErrorState(
          message: friendlyError(billing.error!),
          onRetry: () => ref.read(billingServiceProvider).initialize(),
        ),
      ];
    } else if (b!.isPremium) {
      body = [
        HubSuccessState(
          title: 'Premium is active',
          message: b.entitlement.isLifetime
              ? 'Lifetime access. Thank you for supporting the app.'
              : 'Manage or cancel your subscription any time in Google Play.',
        ),
        const SizedBox(height: HubSpace.lg),
        PillButton(label: 'Done', expand: true, large: true, onPressed: _close),
      ];
    } else if (!b.storeAvailable) {
      body = [
        const _Benefits(),
        const SizedBox(height: HubSpace.lg),
        HubErrorState(
          icon: Icons.cloud_off_rounded,
          title: 'Google Play is not available',
          message:
              'Premium can be bought when Google Play is reachable. Everything in the free version keeps working.',
          onRetry: () => ref.read(billingServiceProvider).initialize(),
        ),
      ];
    } else {
      final busy = b.flow == PurchaseFlowStatus.purchasing;
      body = [
        const _Benefits(),
        const SizedBox(height: HubSpace.lg),
        for (final p in b.products) ...[
          _PlanCard(
            product: p,
            selected: _selected == p.id,
            onTap: busy ? null : () => setState(() => _selected = p.id),
          ),
          const SizedBox(height: HubSpace.xs),
        ],
        if (b.products.isEmpty)
          const HubEmptyState(
            icon: Icons.storefront_outlined,
            title: 'No plans to show',
            message: 'Google Play did not return any plans. Try again later.',
            compact: true,
          ),
        const SizedBox(height: HubSpace.sm),
        if (b.flow == PurchaseFlowStatus.pending)
          const HubBanner(
            icon: Icons.hourglass_top_rounded,
            message:
                'Your purchase is waiting for payment approval. Premium turns on as soon as Google Play confirms it.',
          ),
        if (b.flow == PurchaseFlowStatus.error && b.errorMessage != null)
          HubBanner(
            alert: true,
            icon: Icons.error_outline_rounded,
            message: b.errorMessage!,
          ),
        const SizedBox(height: HubSpace.md),
        PillButton(
          key: const Key('paywall-buy'),
          label: _selected == null
              ? 'Choose a plan'
              : 'Continue to Google Play',
          large: true,
          expand: true,
          loading: busy,
          onPressed: _selected == null || busy
              ? null
              : () => ref.read(billingServiceProvider).buy(_selected!),
        ),
        const SizedBox(height: HubSpace.sm),
        Builder(
          builder: (context) {
            final hub = HubTheme.of(context);
            return Text(
              'Monthly and yearly plans renew automatically until you cancel in Google Play > Payments & subscriptions. Lifetime is a single payment. Prices come from Google Play and include local taxes where they apply.',
              textAlign: TextAlign.center,
              style: hub.text.micro,
            );
          },
        ),
        const SizedBox(height: HubSpace.md),
        Row(
          children: [
            Expanded(
              child: PillButton(
                label: 'Restore purchases',
                variant: PillVariant.secondary,
                onPressed: busy
                    ? null
                    : () => ref.read(billingServiceProvider).restore(),
              ),
            ),
            const SizedBox(width: HubSpace.xs),
            Expanded(
              child: PillButton(
                label: 'Not now',
                variant: PillVariant.ghost,
                onPressed: _close,
              ),
            ),
          ],
        ),
      ];
    }

    return GlowPage(
      onBack: _close,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      centerVertically: false,
      glowAlignment: const Alignment(0.8, -1.1),
      children: [
        Builder(
          builder: (context) {
            final hub = HubTheme.of(context);
            return AccentHeadline(
              lead: 'More room for ',
              accent: 'favourites.',
              style: hub.text.display,
            );
          },
        ),
        const SizedBox(height: HubSpace.sm),
        Builder(
          builder: (context) {
            final hub = HubTheme.of(context);
            return Text(
              'Premium adds more for parents. Kids never see this page.',
              style: hub.text.bodyMuted,
            );
          },
        ),
        const SizedBox(height: HubSpace.xl),
        ...body,
      ],
    );
  }
}

class _Benefits extends StatelessWidget {
  const _Benefits();

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return Column(
      children: [
        for (final (icon, title, sub) in _benefits)
          Padding(
            padding: const EdgeInsets.only(bottom: HubSpace.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 22, color: hub.data),
                const SizedBox(width: HubSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: hub.text.cardTitle),
                      Text(sub, style: hub.text.label),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.product, required this.selected, this.onTap});

  final StoreProduct product;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    final (name, terms) = switch (product.period) {
      ProductPeriod.monthly => ('Monthly', 'per month, renews monthly'),
      ProductPeriod.yearly => ('Yearly', 'per year, renews yearly'),
      ProductPeriod.lifetime => ('Lifetime', 'one payment, no renewal'),
    };
    return Semantics(
      button: true,
      selected: selected,
      label: '$name, ${product.price}, $terms',
      excludeSemantics: true,
      child: Material(
        color: selected ? hub.accentSoft : hub.surface,
        borderRadius: hub.innerBorderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(HubSpace.md),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: HubMotion.of(context, HubMotion.fast),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? hub.ink : Colors.transparent,
                    border: Border.all(
                      color: selected ? hub.ink : hub.inkMuted,
                      width: 1.5,
                    ),
                  ),
                  child: selected
                      ? Icon(Icons.check_rounded, size: 16, color: hub.onAccent)
                      : null,
                ),
                const SizedBox(width: HubSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: hub.text.cardTitle),
                      Text(terms, style: hub.text.label),
                    ],
                  ),
                ),
                Text(product.price, style: hub.text.metricSmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
