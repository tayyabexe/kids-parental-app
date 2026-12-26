import 'package:kids_cartoon_hub/ui/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/theme_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: KidsCartoonHubApp(),
    ),
  );
}

class KidsCartoonHubApp extends ConsumerWidget {
  const KidsCartoonHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(currentThemeProvider);
    final themeMode = ref.watch(themeNotifierProvider);

    return MaterialApp(
      title: 'Kids Cartoon Hub',
      theme: theme,
      debugShowCheckedModeBanner: false,
      home: ThemeTracerScreen(currentMode: themeMode),
    );
  }
}

class ThemeTracerScreen extends ConsumerWidget {
  final AppThemeMode currentMode;

  const ThemeTracerScreen({super.key, required this.currentMode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isKids = currentMode == AppThemeMode.kids;

    return Scaffold(
      appBar: AppBar(
        title: Text(isKids ? 'Kids Cartoon Hub \u{1F388}' : 'Parent Management Dashboard'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isKids ? Icons.smart_display_rounded : Icons.admin_panel_settings_rounded,
                size: isKids ? 80 : 60,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 20),
              Text(
                isKids
                    ? 'Welcome to Kids Mode!\nSafe, Parent-Approved Cartoons'
                    : 'Parent Control Mode\nManage Videos, Time & Audio',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isKids ? 22 : 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  ref.read(themeNotifierProvider.notifier).toggleTheme();
                },
                icon: Icon(isKids ? Icons.security_rounded : Icons.child_care_rounded),
                label: Text(
                  isKids ? 'Switch to Parent Mode' : 'Preview Kids Mode Theme',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
