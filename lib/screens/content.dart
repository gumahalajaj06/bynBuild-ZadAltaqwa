import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api.dart';
import '../theme.dart';
import 'widgets.dart';

class AdhkarPage extends StatelessWidget {
  final bool standalone;
  const AdhkarPage({super.key, this.standalone = false});
  @override
  Widget build(BuildContext context) => Page1(
        'الأذكار',
        AsyncView<Map<String, dynamic>>(
          load: Api.adhkar,
          builder: (c, m) {
            final keys = m.keys.toList();
            return ListView.builder(
              itemCount: keys.length,
              itemBuilder: (c, i) => Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                child: ListTile(
                  leading: const Icon(Icons.auto_awesome, color: gold),
                  title: Text(keys[i], style: const TextStyle(fontWeight: FontWeight.w700)),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => Navigator.push(
                      c, MaterialPageRoute(builder: (_) => AdhkarListPage(keys[i], m[keys[i]]))),
                ),
              ),
            );
          },
        ),
      );
}

class AdhkarListPage extends StatefulWidget {
  final String title;
  final dynamic raw;
  const AdhkarListPage(this.title, this.raw, {super.key});
  @override
  State<AdhkarListPage> createState() => _AdhkarListPageState();
}

class _AdhkarListPageState extends State<AdhkarListPage> {
  late final List<Map> items = _flatten(widget.raw);
  late final List<int> left = items.map((e) => int.tryParse('${e['count']}') ?? 1).toList();

  static List<Map> _flatten(dynamic r) {
    final out = <Map>[];
    void walk(dynamic x) {
      if (x is List) {
        x.forEach(walk);
      } else if (x is Map && x['content'] != null && '${x['content']}' != 'stop') {
        out.add(x);
      }
    }
    walk(r);
    return out;
  }

  @override
  Widget build(BuildContext context) => Page1(
        widget.title,
        ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (c, i) {
            final e = items[i];
            final done = left[i] == 0;
            return Card(
              color: done ? emerald.withOpacity(.15) : null,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => setState(() => left[i] = left[i] > 0 ? left[i] - 1 : 0),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${e['content']}'.trim(), style: GoogleFonts.amiri(fontSize: 20, height: 1.9)),
                    if ('${e['description'] ?? ''}'.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('${e['description']}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Chip(
                        backgroundColor: done ? emerald : gold.withOpacity(.2),
                        side: BorderSide.none,
                        label: Text(done ? 'تم ✓' : 'المتبقي ${left[i]}',
                            style: TextStyle(color: done ? Colors.white : null)),
                      ),
                    ),
                  ]),
                ),
              ),
            );
          },
        ),
      );
}

class HadithPage extends StatelessWidget {
  final bool standalone;
  const HadithPage({super.key, this.standalone = false});
  @override
  Widget build(BuildContext context) => Page1(
        'الأربعون النووية',
        AsyncView<List>(
          load: Api.nawawi,
          builder: (c, list) => ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (c, i) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('الحديث ${list[i]['hadithnumber']}',
                      style: const TextStyle(color: gold, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text('${list[i]['text']}', style: GoogleFonts.amiri(fontSize: 20, height: 1.9)),
                ]),
              ),
            ),
          ),
        ),
      );
}
