import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class FontSizeControls extends StatelessWidget {
  const FontSizeControls({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, child) {
        return Row(
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: settings.fontSizeOffset > -4
                  ? () {
                      settings.setFontSize(settings.fontSizeOffset - 1);
                    }
                  : null,
            ),
            Expanded(
              child: Slider(
                value: settings.fontSizeOffset,
                min: -4,
                max: 8,
                divisions: 12,
                label: '${(16 + settings.fontSizeOffset).round()}px',
                onChanged: (value) {
                  settings.setFontSize(value);
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: settings.fontSizeOffset < 8
                  ? () {
                      settings.setFontSize(settings.fontSizeOffset + 1);
                    }
                  : null,
            ),
          ],
        );
      },
    );
  }
}