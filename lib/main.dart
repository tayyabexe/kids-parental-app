import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kids_cartoon_hub/core/theme/parent_theme.dart';
import 'package:kids_cartoon_hub/features/gallery/presentation/component_gallery_screen.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: KidsCartoonHubApp()));
}

/// Temporary root while the router lands: shows the component gallery.
class KidsCartoonHubApp extends StatelessWidget {
  const KidsCartoonHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kids Cartoon Hub',
      debugShowCheckedModeBanner: false,
      theme: ParentTheme.themeData,
      home: const ComponentGalleryScreen(),
    );
  }
}
