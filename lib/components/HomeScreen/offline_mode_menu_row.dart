import 'package:finamp/components/MusicScreen/offline_mode_switch_list_tile.dart';
import 'package:finamp/models/finamp_models.dart';
import 'package:finamp/services/finamp_settings_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

/// The "Offline mode" row inside the header's More menu: same setting and the same
/// behaviour as the Settings switch (including the queue-reload prompt that fires
/// when the setting changes). It lives in a disabled (non-popping) PopupMenuItem so
/// the user can flip the switch and keep the menu open.
class OfflineModeMenuRow extends ConsumerWidget {
  const OfflineModeMenuRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOffline = ref.watch(finampSettingsProvider.isOffline);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(isOffline ? TablerIcons.cloud_off : TablerIcons.cloud, size: 20),
        const SizedBox(width: 12),
        const Expanded(child: Text('Offline mode')),
        Switch.adaptive(
          value: isOffline,
          onChanged: (value) => setJellyAmpOfflineMode(value),
        ),
      ],
    );
  }
}
