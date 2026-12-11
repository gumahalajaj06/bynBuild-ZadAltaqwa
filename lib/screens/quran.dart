import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import '../services/api.dart';
import '../theme.dart';
import 'widgets.dart';

class SurahListPage extends StatelessWidget {
  final bool standalone;
  const SurahListPage({super.key, this.standalone = false});
  @override
  Widget build(BuildContext context) => Page1(
        'القرآن الكريم',
        AsyncView<List>(
          load: Api.surahs,
          builder: (c, list) => ListView.builder(
            itemCount: list.length,
            itemBuilder: (c, i) {
              final s = list[i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: emerald, child: Text('${s['number']}', style: const TextStyle(color: Colors.white))),
                  title: Text(s['name'], style: GoogleFonts.amiri(fontSize: 22, fontWeight: FontWeight.bold)),
                  subtitle: Text('${s['revelationType'] == 'Meccan' ? 'مكية' : 'مدنية'} • ${s['numberOfAyahs']} آية'),
                  onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => SurahPage(s['number'], s['name']))),
                ),
              );
            },
          ),
        ),
      );
}

class SurahPage extends StatefulWidget {
  final int n;
  final String name;
  const SurahPage(this.n, this.name, {super.key});
  @override
  State<SurahPage> createState() => _SurahPageState();
}

class _SurahPageState extends State<SurahPage> {
  final player = AudioPlayer();
  bool playing = false;

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (playing) {
      await player.pause();
    } else {
      if (player.audioSource == null) await player.setUrl(Api.surahAudio(widget.n));
      player.play();
    }
    setState(() => playing = !playing);
  }

  @override
  Widget build(BuildContext context) => Page1(
        widget.name,
        AsyncView<List>(
          load: () => Api.ayahs(widget.n),
          builder: (c, ayahs) => ListView(padding: const EdgeInsets.all(20), children: [
            Text.rich(
              TextSpan(children: [
                for (final a in ayahs) ...[
                  TextSpan(text: '${a['text']} '),
                  TextSpan(text: '﴿${a['numberInSurah']}﴾ ', style: const TextStyle(color: gold)),
                ]
              ]),
              textAlign: TextAlign.justify,
              style: GoogleFonts.amiriQuran(fontSize: 26, height: 2.2),
            ),
          ]),
        ),
        actions: [IconButton(icon: Icon(playing ? Icons.pause_circle : Icons.play_circle), iconSize: 32, onPressed: _toggle)],
      );
}
