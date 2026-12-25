import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WallpaperShopApp());
}

class WallpaperItem {
  final String id;
  final String title;
  final String category;
  final double price;
  final bool premium;
  final String resolution;
  final bool isLocal;
  final String imagePath;

  const WallpaperItem({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
    required this.premium,
    required this.resolution,
    required this.isLocal,
    required this.imagePath,
  });
}

const List<WallpaperItem> kWallpapers = [
  WallpaperItem(
    id: 'wp1',
    title: 'Amoled Horizon',
    category: 'Amoled',
    price: 1.99,
    premium: true,
    resolution: '4K',
    isLocal: false,
    imagePath:
        'https://images.unsplash.com/photo-1519681393784-d120267933ba?auto=format&fit=crop&w=900&q=80',
  ),
  WallpaperItem(
    id: 'wp2',
    title: 'Neon Rain',
    category: 'Neon',
    price: 1.49,
    premium: true,
    resolution: '4K',
    isLocal: false,
    imagePath:
        'https://images.unsplash.com/photo-1504384308090-c894fdcc538d?auto=format&fit=crop&w=900&q=80',
  ),
  WallpaperItem(
    id: 'wp3',
    title: 'Calm Peaks',
    category: 'Nature',
    price: 0,
    premium: false,
    resolution: '4K',
    isLocal: false,
    imagePath:
        'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=900&q=80',
  ),
  WallpaperItem(
    id: 'wp4',
    title: 'Midnight Grid',
    category: 'Neon',
    price: 2.49,
    premium: true,
    resolution: '4K',
    isLocal: false,
    imagePath:
        'https://images.unsplash.com/photo-1550745165-9bc0b252726f?auto=format&fit=crop&w=900&q=80',
  ),
  WallpaperItem(
    id: 'wp5',
    title: 'Obsidian Silk',
    category: 'Amoled',
    price: 2.99,
    premium: true,
    resolution: 'HD+',
    isLocal: true,
    imagePath: 'assets/obsidian_silk.jpg',
  ),
  WallpaperItem(
    id: 'wp6',
    title: 'Cyber Alley',
    category: 'Neon',
    price: 1.99,
    premium: true,
    resolution: 'HD+',
    isLocal: true,
    imagePath: 'assets/cyber_alley.jpg',
  ),
  WallpaperItem(
    id: 'wp7',
    title: 'Misty Valley',
    category: 'Nature',
    price: 1.49,
    premium: true,
    resolution: 'HD+',
    isLocal: true,
    imagePath: 'assets/misty_valley.jpg',
  ),
  WallpaperItem(
    id: 'wp8',
    title: 'Aurora Ridge',
    category: 'Amoled',
    price: 0,
    premium: false,
    resolution: 'HD+',
    isLocal: true,
    imagePath: 'assets/aurora_ridge.jpg',
  ),
];

const List<String> kCategories = ['All', 'Amoled', 'Neon', 'Nature', 'Unlocked'];

class WallpaperShopApp extends StatelessWidget {
  const WallpaperShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wallpaper Shop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0F17),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF38BDF8),
          onPrimary: Color(0xFF041019),
          secondary: Color(0xFF22C55E),
          onSecondary: Color(0xFF052E16),
          surface: Color(0xFF141B29),
          onSurface: Color(0xFFEEF2FF),
        ),
      ),
      home: const ShopHomePage(),
    );
  }
}

class ShopHomePage extends StatefulWidget {
  const ShopHomePage({super.key});

  @override
  State<ShopHomePage> createState() => _ShopHomePageState();
}

class _ShopHomePageState extends State<ShopHomePage> {
  static const String _prefsKey = 'owned_wps';

  final Set<String> _ownedIds = <String>{};
  String _activeCategory = 'All';
  String _searchQuery = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadOwned();
  }

  Future<void> _loadOwned() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_prefsKey) ?? const <String>[];
    if (!mounted) return;
    setState(() {
      _ownedIds
        ..clear()
        ..addAll(saved);
      _loading = false;
    });
  }

  Future<void> _saveOwned() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, _ownedIds.toList());
  }

  bool _isUnlocked(WallpaperItem item) {
    return !item.premium || _ownedIds.contains(item.id);
  }

  List<WallpaperItem> _filteredItems() {
    final query = _searchQuery.trim().toLowerCase();
    return kWallpapers.where((w) {
      final matchesCategory = _activeCategory == 'All'
          ? true
          : _activeCategory == 'Unlocked'
              ? _isUnlocked(w)
              : w.category == _activeCategory;
      if (!matchesCategory) return false;
      if (query.isEmpty) return true;
      return w.title.toLowerCase().contains(query) ||
          w.category.toLowerCase().contains(query) ||
          (w.premium ? 'paid premium' : 'free').contains(query);
    }).toList();
  }

  Future<void> _unlockItem(WallpaperItem item) async {
    setState(() {
      _ownedIds.add(item.id);
    });
    await _saveOwned();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.title} unlocked! දැන් open / preview කළ හැක.'),
        backgroundColor: const Color(0xFF141B29),
      ),
    );
  }

  Future<void> _resetDemo() async {
    setState(() {
      _ownedIds.clear();
      if (_activeCategory == 'Unlocked') {
        _activeCategory = 'All';
      }
    });
    await _saveOwned();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Demo purchases cleared.'),
        backgroundColor: Color(0xFF141B29),
      ),
    );
  }

  Future<void> _openExternal(WallpaperItem item) async {
    if (item.isLocal) {
      _openPreviewSheet(item);
      return;
    }
    final uri = Uri.parse(item.imagePath);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open image link.')),
      );
    }
  }

  void _showBuyDialog(WallpaperItem item) {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF141B29),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFF334155)),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                '${item.category} · ${item.resolution} · \$${item.price.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 180,
                  width: double.infinity,
                  child: _WallpaperImage(item: item, locked: false),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'මිල: \$${item.price.toStringAsFixed(2)} (Demo). Real app එකකදී Google Play Billing / Payment gateway verify වුණාට පසු unlock වේ.',
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: Color(0xFFCBD5E1),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('අවලංගු කරන්න'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E),
                foregroundColor: const Color(0xFF052E16),
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                _unlockItem(item);
              },
              child: const Text('ගෙවා Unlock කරන්න (Demo)'),
            ),
          ],
        );
      },
    );
  }

  void _openPreviewSheet(WallpaperItem item) {
    final unlocked = _isUnlocked(item);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WallpaperPreviewPage(
          item: item,
          unlocked: unlocked,
          onBuyTap: () {
            Navigator.of(context).pop();
            _showBuyDialog(item);
          },
          onOpenExternal: () => _openExternal(item),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unlockedTotal = kWallpapers.where(_isUnlocked).length;
    final items = _filteredItems();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0F17),
        surfaceTintColor: Colors.transparent,
        titleSpacing: 16,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Wallpaper Shop',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            Text(
              '9:16 HD Mobile Wallpapers',
              style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0x2222C55E),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0x6622C55E)),
            ),
            child: Text(
              '$unlockedTotal/${kWallpapers.length}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF86EFAC),
              ),
            ),
          ),
          if (_ownedIds.isNotEmpty)
            IconButton(
              tooltip: 'Reset Demo',
              onPressed: _resetDemo,
              icon: const Icon(Icons.restart_alt_rounded),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search wallpapers...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      filled: true,
                      fillColor: const Color(0xFF141B29),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: const BorderSide(color: Color(0xFF1F2A3D)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: const BorderSide(color: Color(0xFF1F2A3D)),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: kCategories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      final cat = kCategories[idx];
                      final selected = cat == _activeCategory;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        selectedColor: const Color(0xFF38BDF8),
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? const Color(0xFF041019)
                              : const Color(0xFFEEF2FF),
                        ),
                        backgroundColor: const Color(0xFF141B29),
                        side: BorderSide(
                          color: selected
                              ? const Color(0xFF38BDF8)
                              : const Color(0xFF1F2A3D),
                        ),
                        onSelected: (_) =>
                            setState(() => _activeCategory = cat),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: items.isEmpty
                      ? const Center(
                          child: Text(
                            'No matching wallpapers found.',
                            style: TextStyle(color: Color(0xFF94A3B8)),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.56,
                          ),
                          itemCount: items.length,
                          itemBuilder: (_, index) {
                            final item = items[index];
                            final unlocked = _isUnlocked(item);
                            return _WallpaperCard(
                              item: item,
                              unlocked: unlocked,
                              onPreview: () => _openPreviewSheet(item),
                              onAction: () => unlocked
                                  ? _openExternal(item)
                                  : _showBuyDialog(item),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _WallpaperCard extends StatelessWidget {
  final WallpaperItem item;
  final bool unlocked;
  final VoidCallback onPreview;
  final VoidCallback onAction;

  const _WallpaperCard({
    required this.item,
    required this.unlocked,
    required this.onPreview,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final badgeText = !item.premium
        ? 'FREE'
        : unlocked
            ? 'OWNED'
            : '\$${item.price.toStringAsFixed(2)}';
    final badgeBg = !item.premium
        ? const Color(0xE022C55E)
        : unlocked
            ? const Color(0xE038BDF8)
            : const Color(0xCC020617);
    final badgeFg = (!item.premium || unlocked)
        ? const Color(0xFF041019)
        : const Color(0xFFEEF2FF);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF141B29),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1F2A3D)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: onPreview,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _WallpaperImage(item: item, locked: !unlocked),
                  Positioned(
                    top: 8,
                    left: 8,
                    right: 8,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badgeText,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: badgeFg,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xBB020617),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            item.resolution,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFCBD5E1),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!unlocked)
                    Container(
                      color: const Color(0x94020617),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.lock_rounded, color: Colors.white, size: 28),
                          SizedBox(height: 6),
                          Text(
                            'LOCKED',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.category,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                    Text(
                      unlocked ? 'Unlocked' : 'Paid',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: unlocked
                            ? const Color(0xFF86EFAC)
                            : const Color(0xFFFBBF24),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: unlocked
                          ? const Color(0xFF22C55E)
                          : const Color(0xFF38BDF8),
                      foregroundColor: unlocked
                          ? const Color(0xFF052E16)
                          : const Color(0xFF041019),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: onAction,
                    child: Text(
                      unlocked
                          ? (item.isLocal ? 'Preview' : 'Open / Download')
                          : 'Buy to Unlock',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WallpaperImage extends StatelessWidget {
  final WallpaperItem item;
  final bool locked;

  const _WallpaperImage({required this.item, required this.locked});

  @override
  Widget build(BuildContext context) {
    final child = item.isLocal
        ? Image.asset(item.imagePath, fit: BoxFit.cover)
        : Image.network(
            item.imagePath,
            fit: BoxFit.cover,
            loadingBuilder: (_, img, progress) {
              if (progress == null) return img;
              return Container(
                color: const Color(0xFF0F172A),
                child: const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            },
            errorBuilder: (_, __, ___) => Container(
              color: const Color(0xFF0F172A),
              alignment: Alignment.center,
              padding: const EdgeInsets.all(12),
              child: Text(
                item.title,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
          );

    if (!locked) return child;
    return ColorFiltered(
      colorFilter: ColorFilter.mode(
        Colors.black.withOpacity(0.18),
        BlendMode.darken,
      ),
      child: child,
    );
  }
}

class WallpaperPreviewPage extends StatefulWidget {
  final WallpaperItem item;
  final bool unlocked;
  final VoidCallback onBuyTap;
  final VoidCallback onOpenExternal;

  const WallpaperPreviewPage({
    super.key,
    required this.item,
    required this.unlocked,
    required this.onBuyTap,
    required this.onOpenExternal,
  });

  @override
  State<WallpaperPreviewPage> createState() => _WallpaperPreviewPageState();
}

class _WallpaperPreviewPageState extends State<WallpaperPreviewPage> {
  bool _showClock = true;

  @override
  Widget build(BuildContext context) {
    final now = TimeOfDay.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _WallpaperImage(item: widget.item, locked: false),
          if (_showClock)
            SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 56),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.item.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          shadows: [
                            Shadow(blurRadius: 10, color: Colors.black54),
                          ],
                        ),
                      ),
                      Text(
                        '$hh:$mm',
                        style: const TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.05,
                          shadows: [
                            Shadow(blurRadius: 18, color: Colors.black54),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    backgroundColor: const Color(0xAA020617),
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    ),
                  ),
                  ActionChip(
                    backgroundColor: const Color(0xAA020617),
                    label: Text(
                      _showClock ? 'Hide Clock' : 'Show Clock',
                      style: const TextStyle(color: Colors.white),
                    ),
                    onPressed: () => setState(() => _showClock = !_showClock),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: widget.unlocked
                      ? (widget.item.isLocal
                          ? FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF22C55E),
                                foregroundColor: const Color(0xFF052E16),
                              ),
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.check_circle_rounded),
                              label: const Text(
                                'Unlocked in App',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                            )
                          : FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF22C55E),
                                foregroundColor: const Color(0xFF052E16),
                              ),
                              onPressed: widget.onOpenExternal,
                              icon: const Icon(Icons.open_in_new_rounded),
                              label: const Text(
                                'Open / Download Full Image',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ))
                      : FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF38BDF8),
                            foregroundColor: const Color(0xFF041019),
                          ),
                          onPressed: widget.onBuyTap,
                          icon: const Icon(Icons.lock_open_rounded),
                          label: Text(
                            'Buy to Unlock — \$${widget.item.price.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
