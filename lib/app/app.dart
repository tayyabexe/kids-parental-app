import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';
import 'package:kids_cartoon_hub/core/theme/glow_theme.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'router.dart';

class KidsCartoonHubApp extends ConsumerWidget {
  const KidsCartoonHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Restore session, reconnect downloads, scan storage, load billing.
    ref.watch(appBootstrapProvider);
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Kids Cartoon Hub',
      debugShowCheckedModeBanner: false,
      // Each route applies its own theme (A, B or C) with HubThemeScope; the
      // app-level theme only covers the moment before the first frame.
      theme: GlowTheme.themeData,
      routerConfig: router,
    );
  }
}
