import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kids_cartoon_hub/app/routes.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/hub_theme.dart';
import 'package:kids_cartoon_hub/core/theme/theme_provider.dart';
import 'package:kids_cartoon_hub/core/theme/tokens.dart';
import 'package:kids_cartoon_hub/ui/components/components.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../../kids/presentation/kids_frame.dart';
import 'player_engine.dart';

/// Kids player (PLAY-01..05, VOLM-03, REST-04), Theme C. Landscape,
/// immersive, huge auto-hiding controls, local file only, no share or
/// open-with. Saves progress every 5 s and pauses on audio-focus loss.
class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({super.key, required this.videoId});

  final String videoId;

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

enum _Phase { loading, playing, ended, error, noFocus }

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  KidsPlayerEngine? _engine;
  VideoItem? _video;
  _Phase _phase = _Phase.loading;
  bool _controlsVisible = true;
  bool _pausedByFocus = false;
  Timer? _hideTimer;
  Timer? _saveTimer;
  StreamSubscription<AudioFocusChange>? _focusSub;
  final Stopwatch _watched = Stopwatch();
  bool _completedHandled = false;
  late final PlaybackService _playback = ref.read(playbackServiceProvider);
  late final KioskService _kiosk = ref.read(kioskServiceProvider);

  @override
  void initState() {
    super.initState();
    _playback;
    _kiosk;
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final video = await ref
        .read(contentServiceProvider)
        .getVideo(widget.videoId);
    if (!mounted) return;
    if (video == null || !video.isPlayable) {
      setState(() => _phase = _Phase.error);
      return;
    }
    _video = video;
    final kiosk = ref.read(kioskServiceProvider);
    final focus = await kiosk.requestAudioFocus();
    if (!mounted) return;
    if (!focus) {
      setState(() => _phase = _Phase.noFocus);
      return;
    }
    _focusSub = kiosk.audioFocusChanges().listen(_onFocus);
    final engine = ref.read(playerEngineFactoryProvider)(video.localFilePath!);
    _engine = engine;
    try {
      await engine.initialize();
      final resume = await ref
          .read(playbackServiceProvider)
          .resumePositionMs(video.id);
      if (resume > 0) await engine.seekTo(Duration(milliseconds: resume));
      if (!mounted) return;
      engine.addListener(_onEngine);
      await engine.play();
      _watched.start();
      _saveTimer = Timer.periodic(
        const Duration(seconds: 5),
        (_) => _saveProgress(),
      );
      setState(() => _phase = _Phase.playing);
      _scheduleHide();
    } catch (_) {
      if (mounted) setState(() => _phase = _Phase.error);
    }
  }

  void _onFocus(AudioFocusChange change) {
    final e = _engine;
    if (e == null) return;
    switch (change) {
      case AudioFocusChange.loss:
      case AudioFocusChange.lossTransient:
        if (e.isPlaying) {
          _pausedByFocus = true;
          _pause();
        }
      case AudioFocusChange.gain:
        if (_pausedByFocus) {
          _pausedByFocus = false;
          _play();
        }
      case AudioFocusChange.lossTransientCanDuck:
        break;
    }
  }

  void _onEngine() {
    final e = _engine;
    if (e == null || !mounted) return;
    if (e.hasError && _phase != _Phase.error) {
      setState(() => _phase = _Phase.error);
      return;
    }
    final ended =
        e.isInitialized &&
        e.duration > Duration.zero &&
        e.position >= e.duration - const Duration(milliseconds: 300) &&
        !e.isPlaying;
    if (ended && !_completedHandled) {
      _completedHandled = true;
      _onCompleted();
    }
    setState(() {});
  }

  Future<void> _saveProgress() async {
    final e = _engine;
    final v = _video;
    if (e == null || v == null || !e.isInitialized) return;
    final delta = _watched.elapsed;
    _watched.reset();
    await ref
        .read(playbackServiceProvider)
        .saveProgress(
          v.id,
          positionMs: e.position.inMilliseconds,
          durationMs: e.duration.inMilliseconds,
          watchedDelta: delta,
        );
  }

  Future<void> _onCompleted() async {
    final v = _video!;
    _watched.stop();
    await _saveProgress();
    await ref
        .read(playbackServiceProvider)
        .markCompleted(v.id, durationMs: _engine!.duration.inMilliseconds);
    final autoplay =
        ref.read(parentSettingsProvider).valueOrNull?.autoplayNext ?? false;
    if (autoplay) {
      final next = await ref.read(playbackServiceProvider).nextInCategory(v.id);
      if (next != null && mounted) {
        context.pushReplacement(Routes.play(next.id));
        return;
      }
    }
    if (mounted) setState(() => _phase = _Phase.ended);
  }

  Future<void> _play() async {
    await _engine?.play();
    _watched.start();
    _scheduleHide();
    if (mounted) setState(() {});
  }

  Future<void> _pause() async {
    await _engine?.pause();
    _watched.stop();
    _hideTimer?.cancel();
    if (mounted) setState(() => _controlsVisible = true);
    unawaited(_saveProgress());
  }

  Future<void> _seek(int seconds) async {
    final e = _engine;
    if (e == null) return;
    var target = e.position + Duration(seconds: seconds);
    if (target < Duration.zero) target = Duration.zero;
    if (target > e.duration) target = e.duration;
    await e.seekTo(target);
    _scheduleHide();
  }

  Future<void> _replay() async {
    _completedHandled = false;
    await _engine?.seekTo(Duration.zero);
    setState(() => _phase = _Phase.playing);
    await _play();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    if (!(_engine?.isPlaying ?? false)) return;
    _hideTimer = Timer(HubMotion.controlsAutoHide, () {
      if (mounted && (_engine?.isPlaying ?? false)) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  void _toggleControls() {
    setState(() => _controlsVisible = !_controlsVisible);
    if (_controlsVisible) _scheduleHide();
  }

  void _exit() => context.canPop() ? context.pop() : context.go(Routes.kids);

  @override
  void dispose() {
    _hideTimer?.cancel();
    _saveTimer?.cancel();
    _focusSub?.cancel();
    final e = _engine;
    final v = _video;
    if (e != null && v != null && e.isInitialized) {
      unawaited(
        _playback.saveProgress(
          v.id,
          positionMs: e.position.inMilliseconds,
          durationMs: e.duration.inMilliseconds,
          watchedDelta: _watched.elapsed,
        ),
      );
    }
    e?.removeListener(_onEngine);
    unawaited(e?.pause());
    unawaited(e?.dispose());
    unawaited(_kiosk.abandonAudioFocus());
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Time is up: stop at once; the router then shows "Screen time is over".
    ref.listen<AsyncValue<SessionState>>(sessionStateProvider, (_, next) {
      if (next.valueOrNull is SessionExpired) _engine?.pause();
    });
    return HubThemeScope(
      variant: HubVariant.kids,
      child: Builder(
        builder: (context) {
          final hub = HubTheme.of(context);
          return Scaffold(
            backgroundColor: HubPalette.black,
            body: switch (_phase) {
              _Phase.loading => const Center(
                child: HubLoadingState(label: 'Getting ready', blocks: 1),
              ),
              _Phase.error => _Message(
                icon: Icons.sentiment_dissatisfied_rounded,
                title: 'This one cannot play',
                onHome: _exit,
              ),
              _Phase.noFocus => _Message(
                icon: Icons.phone_in_talk_rounded,
                title: 'Wait a moment',
                onHome: _exit,
                onRetry: () {
                  setState(() => _phase = _Phase.loading);
                  _load();
                },
              ),
              _Phase.ended => _EndCard(onReplay: _replay, onHome: _exit),
              _Phase.playing => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggleControls,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(
                      child: AspectRatio(
                        aspectRatio: _engine!.aspectRatio,
                        child: _engine!.buildView(),
                      ),
                    ),
                    AnimatedOpacity(
                      opacity: _controlsVisible ? 1 : 0,
                      duration: HubMotion.of(context, HubMotion.medium),
                      child: IgnorePointer(
                        ignoring: !_controlsVisible,
                        child: _Controls(
                          engine: _engine!,
                          title: _video?.title ?? '',
                          onPlayPause: () =>
                              _engine!.isPlaying ? _pause() : _play(),
                          onBack10: () => _seek(-10),
                          onForward10: () => _seek(10),
                          onExit: _exit,
                          onInteract: _scheduleHide,
                        ),
                      ),
                    ),
                    Positioned(
                      top: hub.edge / 2,
                      left: hub.edge / 2,
                      child: const SafeArea(child: ParentExitCorner()),
                    ),
                  ],
                ),
              ),
            },
          );
        },
      ),
    );
  }
}

class _Controls extends ConsumerWidget {
  const _Controls({
    required this.engine,
    required this.title,
    required this.onPlayPause,
    required this.onBack10,
    required this.onForward10,
    required this.onExit,
    required this.onInteract,
  });

  final KidsPlayerEngine engine;
  final String title;
  final VoidCallback onPlayPause;
  final VoidCallback onBack10;
  final VoidCallback onForward10;
  final VoidCallback onExit;
  final VoidCallback onInteract;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = HubTheme.of(context);
    final volume = ref.watch(childVolumeProvider).valueOrNull ?? 1;
    final d = engine.duration.inMilliseconds;
    final p = d <= 0 ? 0.0 : engine.position.inMilliseconds / d;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            HubPalette.posterDeep.withValues(alpha: 0.75),
            HubPalette.posterDeep.withValues(alpha: 0.15),
            HubPalette.posterDeep.withValues(alpha: 0.75),
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            hub.edge + 40,
            HubSpace.sm,
            hub.edge,
            HubSpace.md,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  KidsRoundButton(
                    icon: Icons.home_rounded,
                    semanticLabel: 'Back to cartoons',
                    onPressed: onExit,
                  ),
                  const SizedBox(width: HubSpace.md),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: hub.text.title,
                    ),
                  ),
                  const SessionTimeRing(size: 52),
                ],
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  KidsRoundButton(
                    icon: Icons.replay_10_rounded,
                    semanticLabel: 'Back 10 seconds',
                    size: 76,
                    onPressed: onBack10,
                  ),
                  const SizedBox(width: HubSpace.xl),
                  KidsRoundButton(
                    key: const Key('player-play-pause'),
                    icon: engine.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    semanticLabel: engine.isPlaying ? 'Pause' : 'Play',
                    size: 104,
                    accent: true,
                    onPressed: onPlayPause,
                  ),
                  const SizedBox(width: HubSpace.xl),
                  KidsRoundButton(
                    icon: Icons.forward_10_rounded,
                    semanticLabel: 'Forward 10 seconds',
                    size: 76,
                    onPressed: onForward10,
                  ),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(flex: 3, child: KidsProgressStrip(value: p)),
                  const SizedBox(width: HubSpace.lg),
                  Icon(Icons.volume_down_rounded, color: hub.ink, size: 30),
                  Expanded(
                    flex: 2,
                    child: Semantics(
                      label: 'Volume',
                      child: Slider(
                        value: volume.clamp(0.0, 1.0),
                        onChanged: (v) {
                          onInteract();
                          ref.read(kioskServiceProvider).setChildVolume(v);
                        },
                      ),
                    ),
                  ),
                  Icon(Icons.volume_up_rounded, color: hub.ink, size: 30),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EndCard extends StatelessWidget {
  const _EndCard({required this.onReplay, required this.onHome});
  final VoidCallback onReplay;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return PosterBackground(
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.celebration_rounded, size: 72, color: hub.accent),
              const SizedBox(height: HubSpace.md),
              Text('The end!', style: hub.text.display),
              const SizedBox(height: HubSpace.lg),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  KidsRoundButton(
                    icon: Icons.replay_rounded,
                    semanticLabel: 'Watch again',
                    size: 88,
                    onPressed: onReplay,
                  ),
                  const SizedBox(width: HubSpace.xl),
                  KidsRoundButton(
                    icon: Icons.home_rounded,
                    semanticLabel: 'Back to cartoons',
                    size: 88,
                    accent: true,
                    onPressed: onHome,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.onHome,
    this.onRetry,
  });
  final IconData icon;
  final String title;
  final VoidCallback onHome;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return PosterBackground(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 72, color: hub.accent),
                const SizedBox(height: HubSpace.md),
                Text(title, style: hub.text.title, textAlign: TextAlign.center),
                const SizedBox(height: HubSpace.lg),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onRetry != null) ...[
                      KidsRoundButton(
                        icon: Icons.refresh_rounded,
                        semanticLabel: 'Try again',
                        size: 80,
                        onPressed: onRetry,
                      ),
                      const SizedBox(width: HubSpace.xl),
                    ],
                    KidsRoundButton(
                      icon: Icons.home_rounded,
                      semanticLabel: 'Back to cartoons',
                      size: 80,
                      accent: true,
                      onPressed: onHome,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
