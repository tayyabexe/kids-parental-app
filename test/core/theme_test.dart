import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kids_cartoon_hub/core/theme/parent_theme.dart';
import 'package:kids_cartoon_hub/core/theme/kids_theme.dart';
import 'package:kids_cartoon_hub/core/theme/theme_provider.dart';

void main() {
  group('Dual Theme Architecture Tests', () {
    test('ParentTheme and KidsTheme have distinct color schemes', () {
      final parentTheme = ParentTheme.themeData;
      final kidsTheme = KidsTheme.themeData;

      expect(parentTheme.colorScheme.primary, equals(ParentTheme.primaryColor));
      expect(kidsTheme.colorScheme.primary, equals(KidsTheme.primaryColor));
      expect(parentTheme.colorScheme.primary != kidsTheme.colorScheme.primary, isTrue);
    });

    test('KidsTheme enforces child-friendly minimum button touch target height', () {
      final kidsTheme = KidsTheme.themeData;
      final buttonStyle = kidsTheme.elevatedButtonTheme.style;
      final minSize = buttonStyle?.minimumSize?.resolve({});

      expect(minSize, isNotNull);
      expect(minSize!.height, greaterThanOrEqualTo(56.0));
    });

    test('ThemeNotifier toggles between Parent and Kids mode cleanly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(themeNotifierProvider), equals(AppThemeMode.parent));
      expect(container.read(currentThemeProvider).colorScheme.primary, equals(ParentTheme.primaryColor));

      container.read(themeNotifierProvider.notifier).setKidsMode();
      expect(container.read(themeNotifierProvider), equals(AppThemeMode.kids));
      expect(container.read(currentThemeProvider).colorScheme.primary, equals(KidsTheme.primaryColor));

      container.read(themeNotifierProvider.notifier).toggleTheme();
      expect(container.read(themeNotifierProvider), equals(AppThemeMode.parent));
    });
  });
}

