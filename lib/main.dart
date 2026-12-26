import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'app/app.dart';

export 'app/app.dart' show KidsCartoonHubApp;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: KidsCartoonHubApp()));
}
