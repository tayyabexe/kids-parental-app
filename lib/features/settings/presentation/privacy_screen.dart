import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/theme_provider.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

const _sections = [
  (
    Icons.block_rounded,
    'No ads, no tracking',
    'The app shows no ads and contains no analytics or advertising tools. It never collects advertising IDs, device IDs or location.',
  ),
  (
    Icons.phone_android_rounded,
    'Everything stays on this phone',
    'Videos, pictures, watch history, settings and child profile names are stored only inside the app on this phone. There is no account and no cloud copy.',
  ),
  (
    Icons.lock_outline_rounded,
    'Your PIN',
    'The PIN is never stored as typed. Only a salted, slow hash is kept in the phone\'s secure storage.',
  ),
  (
    Icons.cloud_download_outlined,
    'Internet use',
    'The app goes online only to download a video link you add, and to talk to Google Play when you buy or restore Premium.',
  ),
  (
    Icons.child_care_rounded,
    'Kids Mode',
    'Children cannot reach settings, links, downloads or purchases. Purchases happen only in the parent area through Google Play.',
  ),
  (
    Icons.delete_outline_rounded,
    'Removing data',
    'Delete a video to remove its file. Uninstalling the app removes everything it stored.',
  ),
];

/// Privacy summary (Theme A).
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HubThemeScope(
      variant: HubVariant.parent,
      child: Builder(
        builder: (context) {
          final hub = HubTheme.of(context);
          return HubScaffold(
            header: HubHeader(
              title: 'Privacy',
              subtitle: 'Plain words, no small print',
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go(Routes.settings),
            ),
            body: ListView(
              padding: EdgeInsets.fromLTRB(hub.edge, 0, hub.edge, HubSpace.xl),
              children: [
                for (final (icon, title, body) in _sections) ...[
                  BentoCard(
                    icon: icon,
                    title: title,
                    child: Text(body, style: hub.text.body),
                  ),
                  SizedBox(height: hub.gap),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
