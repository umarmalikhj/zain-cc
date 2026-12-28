import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/settings/domain/theme_preference.dart';
import '../features/settings/presentation/theme_controller.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class ZainApp extends ConsumerWidget {
  const ZainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preference =
        ref.watch(themeControllerProvider).value ?? ThemePreference.system;

    return MaterialApp.router(
      title: 'Zain Electricals',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: switch (preference) {
        ThemePreference.system => ThemeMode.system,
        ThemePreference.light => ThemeMode.light,
        ThemePreference.dark => ThemeMode.dark,
      },
      routerConfig: ref.watch(routerProvider),
    );
  }
}
