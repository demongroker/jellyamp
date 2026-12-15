import 'package:finamp/components/SettingsScreen/finamp_settings_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/finamp_models.dart';
import '../../services/finamp_settings_helper.dart';

/// P1: library density — comfortable / compact / ultra-compact list rows.
class LibraryDensityDropdownListTile extends ConsumerWidget {
  const LibraryDensityDropdownListTile({super.key});

  static String labelFor(int density) => switch (density) {
    LibraryDensity.compact => "Compact",
    LibraryDensity.ultraCompact => "Ultra-compact",
    _ => "Comfortable",
  };

  static IconData iconFor(int density) => switch (density) {
    LibraryDensity.compact => Icons.density_medium,
    LibraryDensity.ultraCompact => Icons.density_small,
    _ => Icons.density_large,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      title: const Text("Library density"),
      subtitle: Column(
        spacing: 4.0,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Row height in library and search lists."),
          FinampSettingsDropdown<int>(
            dropdownItems:
                LibraryDensity.values
                    .map(
                      (e) => DropdownMenuEntry<int>(
                        value: e,
                        label: labelFor(e),
                        leadingIcon: Icon(iconFor(e)),
                      ),
                    )
                    .toList(),
            selectedValue: ref.watch(finampSettingsProvider.libraryDensity),
            onSelected: (value) {
              if (value != null) {
                FinampSetters.setLibraryDensity(value);
              }
            },
          ),
        ],
      ),
    );
  }
}
