import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:just_audio/just_audio.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api.dart';
import '../services/location.dart';
import '../services/offline.dart';
import '../theme.dart';
import 'widgets.dart';

class QiblaPage extends StatelessWidget {
  const QiblaPage({super.key});
  @override
  Widget build(BuildContext context) => Page1(
        'اتجاه القبلة',
        FutureBuilder(
          future: currentPosition(),
          builder: (c, s) {
            if (s.hasError) return Center(child: Text('${s.error}'.replaceFirst('Exception: ', '')));
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            return StreamBuilder<QiblahDirection>(
              stream: FlutterQiblah.qiblahStream,
              builder: (c, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final q = snap.data!;
                return Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Transform.rotate(
                      angle: q.qiblah * (math.pi / 180) * -1,
                      child: const Icon(Icons.navigation_rounded, size: 200, color: emerald),
                    ),
                    const SizedBox(height: 16),
                    Text('${q.offset.toStringAsFixed(0)}°  درجة القبلة',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    const Text('ضع الهاتف أفقياً بعيداً عن المعادن'),
                  ]),
                );
              },
            );
          },
        ),
      );
}

class MosquesPage extends StatelessWidget {
  const MosquesPage({super.key});
  @override
  Widget build(BuildContext context) => Page1(
        'المساجد القريبة',
        AsyncView<(LatLng, List)>(
          load: () async {
            final p = await currentPosition();
            return (LatLng(p.latitude, p.longitude), await Api.mosques(p.latitude, p.longitude));
          },
          builder: (c, d) => FlutterMap(
            options: MapOptions(initialCenter: d.$1, initialZoom: 14.5),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.gumah.zadaltaqwa',
              ),
              MarkerLayer(markers: [
                Marker(point: d.$1, width: 40, height: 40, child: const Icon(Icons.my_location, color: Colors.blue, size: 32)),
                for (final m in d.$2)
                  Marker(
                    point: LatLng((m['lat'] as num).toDouble(), (m['lon'] as num).toDouble()),
                    width: 44,
                    height: 44,
                    child: GestureDetector(
                      onTap: () => ScaffoldMessenger.of(c).showSnackBar(
                          SnackBar(content: Text(m['tags']?['name'] ?? m['tags']?['name:ar'] ?? 'مسجد'))),
                      child: const Icon(Icons.mosque_rounded, color: emerald, size: 36),
                    ),
                  ),
              ]),
            ],
          ),
        ),
      );
}

class TasbeehPage extends StatefulWidget {
  const TasbeehPage({super.key});
  @override
  State<TasbeehPage> createState() => _TasbeehPageState();
}

class _TasbeehPageState extends State<TasbeehPage> {
  int n = 0;
  SharedPreferences? prefs;
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) => setState(() {
          prefs = p;
          n = p.getInt('tasbeeh') ?? 0;
        }));
  }

  void _tap() {
    HapticFeedback.lightImpact();
    setState(() => n++);
    prefs?.setInt('tasbeeh', n);
  }

  @override
  Widget build(BuildContext context) => Page1(
        'السبحة',
        Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            GestureDetector(
              onTap: _tap,
              child: Container(
                width: 240,
                height: 240,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [deep, emerald], begin: Alignment.topRight, end: Alignment.bottomLeft),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 24, offset: Offset(0, 10))],
                ),
                alignment: Alignment.center,
                child: Text('$n', style: const TextStyle(color: gold, fontSize: 72, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 28),
            OutlinedButton.icon(
              onPressed: () {
                setState(() => n = 0);
                prefs?.setInt('tasbeeh', 0);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('تصفير'),
            ),
          ]),
        ),
      );
}

class RadioPage extends StatefulWidget {
  const RadioPage({super.key});
  @override
  State<RadioPage> createState() => _RadioPageState();
}

class _RadioPageState extends State<RadioPage> {
  final player = AudioPlayer();
  int? current;
  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Page1(
        'إذاعات القرآن',
        AsyncView<List>(
          load: Api.radios,
          builder: (c, list) => ListView.builder(
            itemCount: list.length,
            itemBuilder: (c, i) => Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              child: ListTile(
                leading: Icon(current == i ? Icons.pause_circle : Icons.play_circle, color: emerald, size: 32),
                title: Text('${list[i]['name']}'),
                onTap: () async {
                  if (current == i) {
                    await player.stop();
                    setState(() => current = null);
                  } else {
                    setState(() => current = i);
                    await player.setUrl('${list[i]['url']}');
                    player.play();
                  }
                },
              ),
            ),
          ),
        ),
      );
}

class NamesPage extends StatelessWidget {
  const NamesPage({super.key});
  @override
  Widget build(BuildContext context) => Page1(
        'أسماء الله الحسنى',
        AsyncView<List>(
          load: Api.names,
          builder: (c, list) => GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1),
            itemCount: list.length,
            itemBuilder: (c, i) => Card(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('${list[i]['number']}', style: const TextStyle(color: gold, fontSize: 12)),
                Text('${list[i]['name']}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              ]),
            ),
          ),
        ),
      );
}


class OfflinePage extends StatefulWidget {
  const OfflinePage({super.key});
  @override
  State<OfflinePage> createState() => _OfflinePageState();
}

class _OfflinePageState extends State<OfflinePage> {
  double v = 0;
  String label = 'جاهز للتحميل';
  bool busy = false;

  Future<void> _go() async {
    setState(() => busy = true);
    try {
      await Offline.downloadAll((p, l) {
        if (mounted) setState(() { v = p; label = l; });
      });
    } catch (e) {
      if (mounted) setState(() => label = 'تعذّر التحميل: تحقق من الإنترنت ثم أعد المحاولة');
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Page1(
        'العمل بدون إنترنت',
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.download_for_offline_rounded, size: 90, color: emerald),
            const SizedBox(height: 16),
            const Text('حمّل القرآن كاملاً والأذكار والأحاديث والأسماء الحسنى لتعمل بدون إنترنت.',
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            LinearProgressIndicator(value: v, minHeight: 8, borderRadius: BorderRadius.circular(8)),
            const SizedBox(height: 8),
            Text(label),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: busy ? null : _go,
              icon: const Icon(Icons.download_rounded),
              label: Text(v >= 1 ? 'تحديث التحميل' : 'ابدأ التحميل'),
            ),
          ]),
        ),
      );
}
