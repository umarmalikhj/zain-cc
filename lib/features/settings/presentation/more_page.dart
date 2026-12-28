import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/backend/backend.dart';
import '../../../core/database/app_database.dart';
import '../../../core/environment/app_environment.dart';
import '../../../core/errors/result.dart';
import '../domain/theme_preference.dart';
import 'theme_controller.dart';

class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preference =
        ref.watch(themeControllerProvider).value ?? ThemePreference.system;
    final databaseStatus = ref
        .watch(databaseReadyProvider)
        .when(
          data: (_) => 'Ready',
          error: (_, _) => 'Unavailable',
          loading: () => 'Opening',
        );

    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Theme', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<ThemePreference>(
            segments: const [
              ButtonSegment(
                value: ThemePreference.system,
                label: Text('System'),
              ),
              ButtonSegment(
                value: ThemePreference.light,
                label: Text('Light'),
              ),
              ButtonSegment(value: ThemePreference.dark, label: Text('Dark')),
            ],
            selected: {preference},
            onSelectionChanged: (selection) =>
                _select(context, ref, selection.single),
          ),
          const SizedBox(height: 24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Environment'),
            trailing: Text(ref.watch(appEnvironmentProvider).label),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Local database'),
            trailing: Text(databaseStatus),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Online services'),
            trailing: Text(
              ref.watch(backendProvider).isConfigured
                  ? 'Configured'
                  : 'Not set up',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _select(
    BuildContext context,
    WidgetRef ref,
    ThemePreference preference,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(themeControllerProvider.notifier)
        .select(preference);
    if (result case Err(:final failure)) {
      messenger.showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }
}
