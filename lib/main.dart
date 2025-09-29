import 'package:flutter/material.dart';
import 'apps/notes_app.dart';
import 'apps/calculator_app.dart';
import 'apps/gallery_app.dart';
import 'apps/settings_app.dart';
import 'apps/clock_app.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  ThemeMode _themeMode = ThemeMode.system;
  int _gridCount = 4;
  int _wallpaperIndex = 0;

  List<AppInfo> _apps = [];

  @override
  void initState() {
    super.initState();
    _apps = [
      AppInfo(id: 'notes', name: 'ノート', icon: Icons.note, builder: (_) => const NotesApp()),
      AppInfo(id: 'calc', name: '電卓', icon: Icons.calculate, builder: (_) => const CalculatorApp()),
  AppInfo(id: 'gallery', name: 'ギャラリー', icon: Icons.photo, builder: (_) => const GalleryApp()),
  AppInfo(id: 'clock', name: '時計', icon: Icons.access_time, builder: (_) => const ClockApp()),
  AppInfo(id: 'settings', name: '設定', icon: Icons.settings, builder: (_) => SettingsApp(
    themeMode: _themeMode,
    gridCount: _gridCount,
    wallpaperIndex: _wallpaperIndex,
    onThemeModeChanged: (m) => setState(() => _themeMode = m),
    onGridCountChanged: (c) => setState(() => _gridCount = c),
    onWallpaperChanged: (i) => setState(() => _wallpaperIndex = i),
      )),
    ];
  }

  void _reorderApp(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final AppInfo item = _apps.removeAt(oldIndex);
      _apps.insert(newIndex, item);
    });
  }

  void _removeApp(String id) {
    setState(() {
  // Do not allow removing system settings app
  if (id == 'settings') return;
  _apps.removeWhere((a) => a.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini OS Launcher',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.light),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.dark),
        brightness: Brightness.dark,
      ),
      themeMode: _themeMode,
      home: LauncherHome(
        apps: _apps,
        gridCount: _gridCount,
        wallpaperIndex: _wallpaperIndex,
        onReorder: _reorderApp,
        onRemove: _removeApp,
        onOpenSettings: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => SettingsApp(
                themeMode: _themeMode,
                gridCount: _gridCount,
                wallpaperIndex: _wallpaperIndex,
                onThemeModeChanged: (m) => setState(() => _themeMode = m),
                onGridCountChanged: (c) => setState(() => _gridCount = c),
                onWallpaperChanged: (i) => setState(() => _wallpaperIndex = i),
              )));
        },
      ),
    );
  }
}

class AppInfo {
  final String id;
  final String name;
  final IconData icon;
  final WidgetBuilder builder;

  AppInfo({
    required this.id,
    required this.name,
    required this.icon,
    required this.builder,
  });
}

class LauncherHome extends StatefulWidget {
  final List<AppInfo> apps;
  final int gridCount;
  final int wallpaperIndex;
  final void Function(int oldIndex, int newIndex) onReorder;
  final void Function(String id) onRemove;
  final VoidCallback onOpenSettings;

  const LauncherHome({
    super.key,
    required this.apps,
    required this.gridCount,
    required this.wallpaperIndex,
    required this.onReorder,
    required this.onRemove,
    required this.onOpenSettings,
  });

  @override
  State<LauncherHome> createState() => _LauncherHomeState();
}

class _LauncherHomeState extends State<LauncherHome> {
  bool _editMode = false;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.apps.where((a) => a.name.contains(_search)).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('ホーム'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_editMode ? Icons.check : Icons.edit),
            onPressed: () => setState(() => _editMode = !_editMode),
            tooltip: _editMode ? '編集終了' : '編集',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: widget.onOpenSettings,
            tooltip: 'OS 設定',
          ),
        ],
      ),
      body: Stack(
        children: [
          // Animated wallpaper background
          Positioned.fill(child: _AnimatedWallpaper(index: widget.wallpaperIndex)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Search bar
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: TextField(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'アプリを検索',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onChanged: (v) => setState(() => _search = v),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Status bar
                  SizedBox(
                    height: 28,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(TimeOfDay.now().format(context), style: const TextStyle(color: Colors.white)),
                        Row(children: [Icon(Icons.signal_cellular_4_bar, size: 16, color: Colors.white), SizedBox(width: 6), Icon(Icons.battery_full, size: 16, color: Colors.white)])
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Grid view for app icons
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: widget.gridCount,
                        mainAxisSpacing: 8.0,
                        crossAxisSpacing: 8.0,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final app = filtered[index];
                        return DragTarget<int>(
                          onAccept: (oldIndex) {
                            widget.onReorder(oldIndex, index);
                          },
                          builder: (context, candidateData, rejectedData) {
                            return Draggable<int>(
                              data: index,
                              feedback: Transform.scale(
                                scale: 1.2,
                                child: _AppIconTile(
                                  app: app,
                                  editMode: _editMode,
                                  onRemove: widget.onRemove,
                                ),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.5,
                                child: _AppIconTile(
                                  app: app,
                                  editMode: _editMode,
                                  onRemove: widget.onRemove,
                                ),
                              ),
                              child: _AppIconTile(
                                app: app,
                                editMode: _editMode,
                                onRemove: widget.onRemove,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 64,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _DockIcon(icon: Icons.phone_android, label: '電話'),
                        _DockIcon(icon: Icons.message, label: 'メッセージ'),
                        _DockIcon(icon: Icons.camera_alt, label: 'カメラ'),
                        GestureDetector(
                          onTap: () => showModalBottomSheet<void>(
                            context: context,
                            builder: (ctx) => Container(
                              height: 400,
                              padding: const EdgeInsets.all(12),
                              child: GridView.count(
                                crossAxisCount: 4,
                                children: widget.apps.map((a) => Column(mainAxisSize: MainAxisSize.min, children: [Icon(a.icon), Text(a.name)])).toList(),
                              ),
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(radius: 20, backgroundColor: Colors.white24, child: const Icon(Icons.apps, color: Colors.white)),
                              const SizedBox(height: 4),
                              const Text('アプリ', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppIconTile extends StatelessWidget {
  final AppInfo app;
  final bool editMode;
  final void Function(String id) onRemove;
  final void Function(String id, int direction) onMove;

  const _AppIconTile({
    required this.app,
    required this.editMode,
    required this.onRemove,
    required this.onMove,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: editMode
          ? null
          : () {
              Navigator.of(context).push(PageRouteBuilder(
                pageBuilder: (context, a1, a2) => FadeTransition(opacity: a1, child: app.builder(context)),
                transitionDuration: const Duration(milliseconds: 300),
              ));
            },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(app.icon, size: 36, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(app.name, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
            ],
          ),
          if (editMode)
            Positioned(
              top: -4,
              left: -4,
              child: GestureDetector(
                onTap: () => onRemove(app.id),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.remove, size: 16, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DockIcon extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DockIcon({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 28),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _AnimatedWallpaper extends StatefulWidget {
  final int index;

  const _AnimatedWallpaper({required this.index});

  @override
  State<_AnimatedWallpaper> createState() => _AnimatedWallpaperState();
}

class _AnimatedWallpaperState extends State<_AnimatedWallpaper> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  static final List<List<Color>> _presets = [
    [Color(0xFF2196F3), Color(0xFF21CBF3)],
    [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
    [Color(0xFFFF512F), Color(0xFFDD2476)],
    [Color(0xFF00B4DB), Color(0xFF0083B0)],
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = _presets[widget.index % _presets.length];
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_ctrl.value);
        final begin = Alignment(-1.0 + 2.0 * t, -1);
        final end = Alignment(1.0 - 2.0 * t, 1);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: begin, end: end, colors: colors),
          ),
          child: Stack(
            children: [
              // subtle overlay pattern
              Positioned.fill(
                child: Opacity(
                  opacity: 0.06,
                  child: Container(color: Colors.black),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

