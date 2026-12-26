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
import 'package:kids_cartoon_hub/ui/format.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import '../../library/presentation/video_status.dart';

/// Quick, offline check of what the parent typed (before the network check).
String? localUrlProblem(String text) {
  final t = text.trim();
  if (t.isEmpty) return null;
  final uri = Uri.tryParse(t);
  if (uri == null ||
      !(uri.scheme == 'http' || uri.scheme == 'https') ||
      uri.host.isEmpty) {
    return 'Links start with https:// or http://';
  }
  return null;
}

/// Add a video (CONT-01..03, DOWN-05), Theme A.
class AddVideoScreen extends ConsumerStatefulWidget {
  const AddVideoScreen({super.key});

  @override
  ConsumerState<AddVideoScreen> createState() => _AddVideoScreenState();
}

class _AddVideoScreenState extends ConsumerState<AddVideoScreen> {
  final _url = TextEditingController();
  final _title = TextEditingController();
  UrlCheckResult? _result;
  bool _checking = false;
  bool _saving = false;
  bool _importing = false;
  String _categoryId = 'educational';
  String? _localProblem;
  int _checkToken = 0;

  @override
  void dispose() {
    _url.dispose();
    _title.dispose();
    super.dispose();
  }

  void _onUrlChanged(String text) {
    setState(() {
      _localProblem = localUrlProblem(text);
      _result = null;
    });
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) {
      if (mounted) showHubToast(context, 'Nothing to paste');
      return;
    }
    _url.text = text;
    _onUrlChanged(text);
    if (_localProblem == null) unawaited(_check());
  }

  Future<void> _check() async {
    final text = _url.text.trim();
    if (text.isEmpty || localUrlProblem(text) != null) return;
    FocusScope.of(context).unfocus();
    final token = ++_checkToken;
    setState(() {
      _checking = true;
      _result = null;
    });
    final r = await ref.read(contentServiceProvider).checkUrl(text);
    if (!mounted || token != _checkToken) return;
    setState(() {
      _checking = false;
      _result = r;
      if (r is UrlCheckDirectMedia) _title.text = r.suggestedTitle;
    });
  }

  Future<void> _save(UrlCheckDirectMedia r) async {
    setState(() => _saving = true);
    try {
      // The card above the button explains why (download and "ready to
      // watch" notices). Android only asks once; a "no" changes nothing else.
      await ref.read(downloadServiceProvider).ensureNotificationPermission();
      await ref
          .read(contentServiceProvider)
          .addFromUrl(
            r,
            title: _title.text.trim().isEmpty ? null : _title.text.trim(),
            categoryId: _categoryId,
          );
      if (!mounted) return;
      showHubToast(
        context,
        'Downloading in the background. We will let you know when it is ready.',
      );
      context.go(Routes.downloads);
    } on FreeLimitReachedException catch (e) {
      if (mounted) {
        setState(() => _result = UrlCheckLimitReached(limit: e.limit));
      }
    } catch (e) {
      if (mounted) showHubToast(context, friendlyError(e), alert: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _import() async {
    setState(() => _importing = true);
    try {
      final imported = await ref
          .read(contentServiceProvider)
          .importFromDevice(categoryId: _categoryId);
      if (!mounted) return;
      if (imported.isEmpty) return;
      showHubToast(
        context,
        imported.length == 1
            ? 'Added "${imported.first.title}"'
            : 'Added ${imported.length} videos',
      );
      context.go(Routes.library);
    } on FreeLimitReachedException catch (e) {
      if (mounted) {
        setState(() => _result = UrlCheckLimitReached(limit: e.limit));
      }
    } catch (e) {
      if (mounted) showHubToast(context, friendlyError(e), alert: true);
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return HubThemeScope(
      variant: HubVariant.parent,
      child: Builder(
        builder: (context) {
          final hub = HubTheme.of(context);
          final quota = ref.watch(videoQuotaProvider).valueOrNull;
          // Warm up categories so the result card can show them at once.
          ref.watch(categoriesProvider);
          final full = quota != null && !quota.canAdd;
          return HubScaffold(
            header: HubHeader(
              title: 'Add a video',
              subtitle: quota?.limit == null
                  ? 'Direct video links or files from this phone'
                  : '${quota!.used} of ${quota.limit} free videos used',
              onBack: () =>
                  context.canPop() ? context.pop() : context.go(Routes.parent),
            ),
            body: ListView(
              padding: EdgeInsets.fromLTRB(hub.edge, 0, hub.edge, HubSpace.xl),
              children: [
                if (full) ...[
                  _UpsellCard(limit: quota.limit!),
                  SizedBox(height: hub.gap),
                ] else ...[
                  BentoCard(
                    icon: Icons.link_rounded,
                    title: 'From a link',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HubTextField(
                          fieldKey: const Key('add-url-field'),
                          controller: _url,
                          hint: 'https://example.com/cartoon.mp4',
                          keyboardType: TextInputType.url,
                          textInputAction: TextInputAction.go,
                          onChanged: _onUrlChanged,
                          onSubmitted: (_) => _check(),
                          error: _localProblem,
                          helper:
                              'A direct link to a video file (.mp4, .webm) you are allowed to download.',
                          trailing: IconButton(
                            tooltip: 'Paste',
                            icon: Icon(
                              Icons.content_paste_rounded,
                              color: hub.ink,
                              size: 20,
                            ),
                            onPressed: _paste,
                          ),
                        ),
                        const SizedBox(height: HubSpace.md),
                        PillButton(
                          key: const Key('add-check'),
                          label: _checking ? 'Checking link' : 'Check link',
                          icon: Icons.travel_explore_rounded,
                          loading: _checking,
                          onPressed:
                              _checking ||
                                  _url.text.trim().isEmpty ||
                                  _localProblem != null
                              ? null
                              : _check,
                        ),
                      ],
                    ),
                  ),
                  if (_result != null) ...[
                    SizedBox(height: hub.gap),
                    _ResultCard(
                      result: _result!,
                      title: _title,
                      categoryId: _categoryId,
                      saving: _saving,
                      onCategory: (id) => setState(() => _categoryId = id),
                      onSave: _save,
                      onImport: _import,
                    ),
                  ],
                  SizedBox(height: hub.gap),
                  BentoCard(
                    icon: Icons.phone_android_rounded,
                    title: 'From this phone',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Builder(
                          builder: (context) => Text(
                            'Pick videos you already have. They are copied into the app, so they play even if the original is deleted.',
                            style: hub.text.label,
                          ),
                        ),
                        const SizedBox(height: HubSpace.md),
                        PillButton(
                          key: const Key('add-import'),
                          label: 'Choose videos',
                          icon: Icons.video_file_outlined,
                          variant: PillVariant.secondary,
                          loading: _importing,
                          onPressed: _importing ? null : _import,
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: hub.gap),
                const _YouTubeNote(),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _UpsellCard extends StatelessWidget {
  const _UpsellCard({required this.limit});
  final int limit;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return BentoCard(
      tone: BentoTone.dark,
      icon: Icons.workspace_premium_outlined,
      title: 'Free library is full',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'The free version keeps up to $limit videos. Delete one to make room, or get Premium for unlimited videos.',
            style: hub.text.label.copyWith(
              color: BentoToneScope.of(context).fgMuted,
            ),
          ),
          const SizedBox(height: HubSpace.md),
          PillButton(
            key: const Key('add-upsell'),
            label: 'See Premium',
            onPressed: () => context.push(Routes.paywall),
          ),
          const SizedBox(height: HubSpace.xs),
          PillButton(
            label: 'Manage library',
            variant: PillVariant.ghost,
            onPressed: () => context.go(Routes.library),
          ),
        ],
      ),
    );
  }
}

class _YouTubeNote extends StatelessWidget {
  const _YouTubeNote();

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return BentoCard(
      icon: Icons.help_outline_rounded,
      title: 'Why not YouTube links?',
      child: Text(
        'YouTube does not allow its videos to be downloaded, so this app never saves them. Use links to video files you have the right to download, or import videos already on your phone.',
        style: hub.text.label,
      ),
    );
  }
}

class _ResultCard extends ConsumerWidget {
  const _ResultCard({
    required this.result,
    required this.title,
    required this.categoryId,
    required this.saving,
    required this.onCategory,
    required this.onSave,
    required this.onImport,
  });

  final UrlCheckResult result;
  final TextEditingController title;
  final String categoryId;
  final bool saving;
  final ValueChanged<String> onCategory;
  final ValueChanged<UrlCheckDirectMedia> onSave;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = HubTheme.of(context);
    switch (result) {
      case final UrlCheckDirectMedia r:
        final cats =
            (ref.watch(categoriesProvider).valueOrNull ??
                    const <CategoryInfo>[])
                .where((c) => !c.isFavorites)
                .toList();
        final tight =
            r.sizeBytes != null &&
            r.freeBytes != null &&
            r.freeBytes! < r.sizeBytes! * 3;
        return BentoCard(
          key: const Key('add-result-media'),
          icon: Icons.check_circle_outline_rounded,
          title: 'Video found',
          chip: const StatusChip(label: 'Ready to save', tone: ChipTone.ok),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: LabelValue(
                      label: 'Type',
                      value: r.extension.toUpperCase(),
                      small: true,
                    ),
                  ),
                  Expanded(
                    child: LabelValue(
                      label: 'Size',
                      value: r.sizeBytes == null
                          ? 'Unknown'
                          : formatBytes(r.sizeBytes),
                      small: true,
                    ),
                  ),
                  if (r.freeBytes != null)
                    Expanded(
                      child: LabelValue(
                        label: 'Free space',
                        value: formatBytes(r.freeBytes),
                        small: true,
                        valueColor: tight ? hub.alertInk : null,
                      ),
                    ),
                ],
              ),
              if (tight) ...[
                const SizedBox(height: HubSpace.sm),
                const HubBanner(
                  alert: true,
                  icon: Icons.warning_amber_rounded,
                  message:
                      'Space is getting tight. This fits, but the phone is nearly full.',
                ),
              ],
              const SizedBox(height: HubSpace.md),
              HubTextField(
                controller: title,
                label: 'Title kids will see',
                maxLength: 80,
              ),
              const SizedBox(height: HubSpace.md),
              Text('Category', style: hub.text.label),
              const SizedBox(height: HubSpace.xs),
              FilterPills<String>(
                wrap: true,
                options: [
                  for (final c in cats)
                    PillOption(c.id, c.name, icon: categoryIconFor(c)),
                ],
                selected: categoryId,
                onSelected: onCategory,
              ),
              const SizedBox(height: HubSpace.md),
              Row(
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    size: 18,
                    color: hub.inkMuted,
                  ),
                  const SizedBox(width: HubSpace.xs),
                  Expanded(
                    child: Text(
                      'It downloads in the background. Allow notifications to hear when it is ready to watch.',
                      style: hub.text.micro,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HubSpace.sm),
              PillButton(
                key: const Key('add-save'),
                label: 'Save and download',
                icon: Icons.download_rounded,
                loading: saving,
                onPressed: saving ? null : () => onSave(r),
              ),
            ],
          ),
        );
      case final UrlCheckYouTube r:
        return BentoCard(
          key: const Key('add-result-youtube'),
          icon: Icons.smart_display_outlined,
          title: 'This is a YouTube link',
          chip: const StatusChip(label: 'Cannot be saved'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(r.explanation, style: hub.text.body),
              const SizedBox(height: HubSpace.md),
              PillButton(
                label: 'Import from phone instead',
                icon: Icons.video_file_outlined,
                variant: PillVariant.secondary,
                onPressed: onImport,
              ),
            ],
          ),
        );
      case UrlCheckDuplicate(:final existingVideoId, :final existingTitle):
        return BentoCard(
          icon: Icons.copy_all_rounded,
          title: 'Already in your library',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                existingTitle == null
                    ? 'This link was added before.'
                    : '"$existingTitle" uses this link.',
                style: hub.text.label,
              ),
              const SizedBox(height: HubSpace.md),
              PillButton(
                label: 'Open it',
                variant: PillVariant.secondary,
                onPressed: () => context.push(Routes.video(existingVideoId)),
              ),
            ],
          ),
        );
      case UrlCheckInsufficientStorage(:final neededBytes, :final freeBytes):
        return BentoCard(
          icon: Icons.sd_storage_outlined,
          title: 'Not enough space',
          chip: const StatusChip(label: 'Needs space', tone: ChipTone.alert),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HubBanner(
                alert: true,
                icon: Icons.warning_amber_rounded,
                message:
                    'This video needs ${formatBytes(neededBytes)} but only ${formatBytes(freeBytes)} is free. Delete some videos or free up space on the phone.',
              ),
              const SizedBox(height: HubSpace.md),
              PillButton(
                label: 'Manage library',
                variant: PillVariant.alert,
                onPressed: () => context.go(Routes.library),
              ),
            ],
          ),
        );
      case UrlCheckLimitReached(:final limit):
        return _UpsellCard(limit: limit);
      case UrlCheckTooLarge(:final sizeBytes, :final maxBytes):
        return _Problem(
          icon: Icons.unfold_more_rounded,
          title: 'Video is too large',
          message:
              'It is ${formatBytes(sizeBytes)}. The largest video the app saves is ${formatBytes(maxBytes)}.',
        );
      case UrlCheckNotVideo():
        return const _Problem(
          icon: Icons.insert_drive_file_outlined,
          title: 'Not a video file',
          message:
              'This link opens a page or another kind of file. Look for a link that ends in .mp4 or .webm.',
        );
      case UrlCheckUnreachable(:final reason):
        return _Problem(
          icon: Icons.cloud_off_rounded,
          title: 'Could not reach the link',
          message: reason,
        );
      case UrlCheckInvalid(:final reason):
        return _Problem(
          icon: Icons.link_off_rounded,
          title: 'That link does not look right',
          message: reason,
        );
    }
  }
}

class _Problem extends StatelessWidget {
  const _Problem({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final hub = HubTheme.of(context);
    return BentoCard(
      key: const Key('add-result-problem'),
      icon: icon,
      title: title,
      child: Text(message, style: hub.text.label),
    );
  }
}
