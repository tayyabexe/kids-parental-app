import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/theme_provider.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

class _Page {
  const _Page(
    this.icon,
    this.eyebrow,
    this.lead,
    this.accent,
    this.body,
    this.points,
  );
  final IconData icon;
  final String eyebrow;
  final String lead;
  final String accent;
  final String body;
  final List<(IconData, String)> points;
}

const _pages = [
  _Page(
    Icons.smart_display_outlined,
    'Welcome',
    'Cartoons you chose, ',
    'nothing else.',
    'You add the videos. Your child sees only those, in a calm, playful space with big pictures and no menus to wander into.',
    [
      (Icons.timer_outlined, 'A timer ends each session behind your PIN'),
      (Icons.volume_down_outlined, 'You set the loudest the volume can go'),
    ],
  ),
  _Page(
    Icons.wifi_off_rounded,
    'Private',
    'Works offline. ',
    'Stays on this phone.',
    'Videos are saved inside the app. No accounts, no ads, no tracking. Nothing about your child leaves the phone.',
    [
      (
        Icons.lock_outline_rounded,
        'Your PIN is stored only as a protected code',
      ),
      (Icons.block_rounded, 'No ads and no analytics, ever'),
    ],
  ),
  _Page(
    Icons.link_rounded,
    'Adding videos',
    'Direct links and ',
    'your own files.',
    'Paste a link to a video file (.mp4 or .webm) you are allowed to download, or pick videos already on your phone.',
    [
      (
        Icons.info_outline_rounded,
        'YouTube does not allow its videos to be saved, so this app never downloads from YouTube. If you paste a YouTube link we will explain and help you add the video another way.',
      ),
    ],
  ),
];

/// First-launch onboarding (Theme B): three calm pages, then PIN setup.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;
  bool _finishing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_page < _pages.length - 1) {
      final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (reduce) {
        _controller.jumpToPage(_page + 1);
      } else {
        await _controller.nextPage(
          duration: HubMotion.medium,
          curve: HubMotion.ease,
        );
      }
      return;
    }
    setState(() => _finishing = true);
    await ref.read(onboardingCompleteProvider.notifier).complete();
  }

  @override
  Widget build(BuildContext context) {
    return HubThemeScope(
      variant: HubVariant.glow,
      child: Builder(
        builder: (context) {
          final hub = HubTheme.of(context);
          final last = _page == _pages.length - 1;
          return HubScaffold(
            glowAlignment: switch (_page) {
              0 => const Alignment(0.9, 1.05),
              1 => const Alignment(-0.9, 1.05),
              _ => const Alignment(0.2, 1.25),
            },
            body: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    hub.edge,
                    HubSpace.md,
                    hub.edge,
                    0,
                  ),
                  child: Row(
                    children: [
                      const AppMark(size: 36),
                      const SizedBox(width: HubSpace.sm),
                      Text('Kids Cartoon Hub', style: hub.text.cardTitle),
                      const Spacer(),
                      Text(
                        '${_page + 1} / ${_pages.length}',
                        style: hub.text.label,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    onPageChanged: (p) => setState(() => _page = p),
                    itemBuilder: (context, i) =>
                        _OnboardingPage(page: _pages[i]),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    hub.edge,
                    0,
                    hub.edge,
                    HubSpace.md,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_pages.length, (i) {
                          return AnimatedContainer(
                            duration: HubMotion.of(context, HubMotion.fast),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _page ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _page ? hub.ink : hub.track,
                              borderRadius: BorderRadius.circular(
                                HubRadius.pill,
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: HubSpace.lg),
                      PillButton(
                        key: const Key('onboarding-next'),
                        label: last ? 'Set up parent PIN' : 'Continue',
                        large: true,
                        expand: true,
                        loading: _finishing,
                        onPressed: _finishing ? null : _next,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.page});
  final _Page page;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        hub.edge,
        HubSpace.xxl,
        hub.edge,
        HubSpace.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: hub.surfaceAlt,
              shape: BoxShape.circle,
            ),
            child: Icon(page.icon, color: hub.ink, size: 30),
          ),
          const SizedBox(height: HubSpace.xl),
          Eyebrow(page.eyebrow),
          const SizedBox(height: HubSpace.sm),
          AccentHeadline(lead: page.lead, accent: page.accent),
          const SizedBox(height: HubSpace.md),
          Text(page.body, style: hub.text.bodyMuted),
          const SizedBox(height: HubSpace.xl),
          for (final (icon, text) in page.points)
            Padding(
              padding: const EdgeInsets.only(bottom: HubSpace.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 20, color: hub.data),
                  const SizedBox(width: HubSpace.sm),
                  Expanded(child: Text(text, style: hub.text.body)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
