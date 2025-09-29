import 'package:flutter/material.dart';

class SettingsApp extends StatefulWidget {
  final ThemeMode themeMode;
  final int gridCount;
  final int wallpaperIndex;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<int> onGridCountChanged;
  final ValueChanged<int> onWallpaperChanged;

  const SettingsApp({
    super.key,
    required this.themeMode,
    required this.gridCount,
  required this.wallpaperIndex,
    required this.onThemeModeChanged,
    required this.onGridCountChanged,
  required this.onWallpaperChanged,
  });

  @override
  State<SettingsApp> createState() => _SettingsAppState();
}

class _SettingsAppState extends State<SettingsApp> {
  late ThemeMode _mode;
  late int _grid;
  late int _wallpaper;

  @override
  void initState() {
    super.initState();
    _mode = widget.themeMode;
    _grid = widget.gridCount;
  _wallpaper = widget.wallpaperIndex;
  }

  void _apply() {
    widget.onThemeModeChanged(_mode);
    widget.onGridCountChanged(_grid);
  widget.onWallpaperChanged(_wallpaper);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('テーマ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            RadioListTile<ThemeMode>(
              title: const Text('システム'),
              value: ThemeMode.system,
              groupValue: _mode,
              onChanged: (v) => setState(() => _mode = v ?? ThemeMode.system),
            ),
            RadioListTile<ThemeMode>(
              title: const Text('ライト'),
              value: ThemeMode.light,
              groupValue: _mode,
              onChanged: (v) => setState(() => _mode = v ?? ThemeMode.system),
            ),
            RadioListTile<ThemeMode>(
              title: const Text('ダーク'),
              value: ThemeMode.dark,
              groupValue: _mode,
              onChanged: (v) => setState(() => _mode = v ?? ThemeMode.system),
            ),
            const SizedBox(height: 16),
            const Text('ホームのアイコン列数', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Slider(
              min: 3,
              max: 6,
              divisions: 3,
              value: _grid.toDouble(),
              label: '$_grid',
              onChanged: (v) => setState(() => _grid = v.round()),
            ),
            const SizedBox(height: 12),
            const Text('壁紙', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                children: List.generate(4, (i) {
                  final presets = [
                    [Color(0xFF2196F3), Color(0xFF21CBF3)],
                    [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
                    [Color(0xFFFF512F), Color(0xFFDD2476)],
                    [Color(0xFF00B4DB), Color(0xFF0083B0)],
                  ];
                  final colors = presets[i];
                  return GestureDetector(
                    onTap: () => setState(() => _wallpaper = i),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      width: 64,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(colors: colors),
                        border: _wallpaper == i ? Border.all(color: Theme.of(context).colorScheme.onPrimary, width: 2) : null,
                      ),
                    ),
                  );
                }),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _apply,
                child: const Text('適用'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
