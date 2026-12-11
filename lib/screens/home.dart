import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/api.dart';
import '../services/location.dart';
import '../services/notifier.dart';
import '../theme.dart';
import 'content.dart';
import 'quran.dart';
import 'tools.dart';

const _names = {'Fajr': 'الفجر', 'Dhuhr': 'الظهر', 'Asr': 'العصر', 'Maghrib': 'المغرب', 'Isha': 'العشاء'};

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic>? data;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await currentPosition();
      final d = await Api.prayer(p.latitude, p.longitude);
      final t = d['timings'] as Map;
      await Notifier.schedule({for (final k in _names.keys) _names[k]!: '${t[k]}'});
      if (mounted) setState(() => data = d);
    } catch (e) {
      if (mounted) setState(() => error = '$e'.replaceFirst('Exception: ', ''));
    }
  }

  ({String name, String time}) _next() {
    final t = data!['timings'] as Map;
    final now = DateTime.now();
    for (final k in _names.keys) {
      final s = '${t[k]}'.split(' ').first.split(':');
      final d = DateTime(now.year, now.month, now.day, int.parse(s[0]), int.parse(s[1]));
      if (d.isAfter(now)) return (name: _names[k]!, time: s.join(':'));
    }
    return (name: 'الفجر', time: '${t['Fajr']}'.split(' ').first);
  }

  @override
  Widget build(BuildContext context) {
    final sections = <(String, IconData, Widget)>[
      ('القرآن الكريم', Icons.menu_book_rounded, const SurahListPage(standalone: true)),
      ('الأذكار', Icons.auto_awesome, const AdhkarPage(standalone: true)),
      ('الأربعون النووية', Icons.format_quote_rounded, const HadithPage(standalone: true)),
      ('القبلة', Icons.explore_rounded, const QiblaPage()),
      ('المساجد القريبة', Icons.mosque_rounded, const MosquesPage()),
      ('السبحة', Icons.fingerprint_rounded, const TasbeehPage()),
      ('إذاعات القرآن', Icons.radio_rounded, const RadioPage()),
      ('أسماء الله الحسنى', Icons.star_rounded, const NamesPage()),
      ('بدون إنترنت', Icons.download_for_offline_rounded, const OfflinePage()),
    ];
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(child: _header()),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.25),
              itemCount: sections.length,
              itemBuilder: (c, i) {
                final s = sections[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => s.$3)),
                  child: Card(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(s.$2, size: 36, color: gold),
                      const SizedBox(height: 8),
                      Text(s.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ).animate().fadeIn(delay: (60 * i).ms).slideY(begin: .15);
              },
            ),
          ),
        ]),
      ),
    );
  }

  Widget _header() {
    Widget inner;
    if (error != null) {
      inner = Text(error!, style: const TextStyle(color: Colors.white), textAlign: TextAlign.center);
    } else if (data == null) {
      inner = const CircularProgressIndicator(color: Colors.white);
    } else {
      final n = _next();
      final h = data!['date']['hijri'];
      final t = data!['timings'] as Map;
      inner = Column(children: [
        Text('${h['weekday']['ar']} ${h['day']} ${h['month']['ar']} ${h['year']} هـ',
            style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 6),
        Text('الصلاة القادمة: ${n.name}', style: const TextStyle(color: Colors.white, fontSize: 18)),
        Text(n.time, style: const TextStyle(color: gold, fontSize: 44, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 6, alignment: WrapAlignment.center, children: [
          for (final k in _names.keys)
            Chip(
              backgroundColor: Colors.white12,
              side: BorderSide.none,
              label: Text('${_names[k]} ${'${t[k]}'.split(' ').first}', style: const TextStyle(color: Colors.white)),
            ),
        ]),
      ]);
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 64, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [deep, emerald], begin: Alignment.topRight, end: Alignment.bottomLeft),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Column(children: [
        const Text('زاد التقوى', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        inner,
      ]),
    ).animate().fadeIn();
  }
}
