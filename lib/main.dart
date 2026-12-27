import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Azkafartv',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F0F0F),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>> dramas = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final s = p.getString("dramas");
      if (!mounted) return;
      if (s == null) {
        setState(() {
          dramas = [];
          loading = false;
        });
      } else {
        final decoded = jsonDecode(s) as List;
        setState(() {
          dramas = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
          loading = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        dramas = [];
        loading = false;
      });
    }
  }

  Future<void> _save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString("dramas", jsonEncode(dramas));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text("Azkafartv"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final res = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddPage()),
              );
              if (res != null && mounted) {
                setState(() => dramas.add(Map<String, dynamic>.from(res)));
                _save();
              }
            },
          ),
        ],
      ),
      body: dramas.isEmpty
          ? const Center(child: Text("Belum ada drama.\nKlik + untuk tambah.", textAlign: TextAlign.center))
          : ListView.builder(
              itemCount: dramas.length,
              itemBuilder: (context, i) {
                final d = dramas[i];
                return ListTile(
                  leading: (d["cover"] ?? "").toString().isNotEmpty
                      ? Image.network(d["cover"], width: 60, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.movie))
                      : const Icon(Icons.movie),
                  title: Text(d["title"]?.toString() ?? "Tanpa Judul"),
                  subtitle: Text(d["desc"]?.toString() ?? ""),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => WatchPage(drama: d)));
                  },
                );
              },
            ),
    );
  }
}

class AddPage extends StatefulWidget {
  const AddPage({super.key});
  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final tTitle = TextEditingController();
  final tCover = TextEditingController();
  final tDesc = TextEditingController();
  final tVideo = TextEditingController();
  @override
  void dispose() {
    tTitle.dispose();
    tCover.dispose();
    tDesc.dispose();
    tVideo.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Drama")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: tTitle, decoration: const InputDecoration(labelText: "Judul")),
            TextField(controller: tCover, decoration: const InputDecoration(labelText: "Link Cover")),
            TextField(controller: tDesc, decoration: const InputDecoration(labelText: "Deskripsi")),
            TextField(controller: tVideo, decoration: const InputDecoration(labelText: "Link Video")),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, {
                  "title": tTitle.text,
                  "cover": tCover.text,
                  "desc": tDesc.text,
                  "video": tVideo.text,
                });
              },
              child: const Text("Simpan"),
            ),
          ],
        ),
      ),
    );
  }
}

class WatchPage extends StatefulWidget {
  final Map<String, dynamic> drama;
  const WatchPage({super.key, required this.drama});
  @override
  State<WatchPage> createState() => _WatchPageState();
}

class _WatchPageState extends State<WatchPage> {
  VideoPlayerController? _c;
  bool _ready = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    final url = (widget.drama["video"] ?? "").toString();
    if (url.isEmpty) return;
    try {
      final c = VideoPlayerController.networkUrl(Uri.parse(url));
      await c.initialize();
      if (!mounted) return;
      setState(() {
        _c = c;
        _ready = true;
      });
      c.play();
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = true);
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.drama["title"]?.toString() ?? "Nonton")),
      body: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: _ready && _c != null
                ? VideoPlayer(_c!)
                : Center(child: _error ? const Text("Video gagal dimuat") : const CircularProgressIndicator()),
          ),
          if (_ready && _c != null)
            IconButton(icon: Icon(_c!.value.isPlaying ? Icons.pause : Icons.play_arrow), onPressed: () {
              if (_c!.value.isPlaying) { _c!.pause(); } else { _c!.play(); }
              setState(() {});
            }),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(widget.drama["desc"]?.toString() ?? ""),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const MonetagAdPage()));
            },
            child: const Text("Buka Iklan"),
          ),
        ],
      ),
    );
  }
}

class MonetagAdPage extends StatefulWidget {
  const MonetagAdPage({super.key});
  @override
  State<MonetagAdPage> createState() => _MonetagAdPageState();
}

class _MonetagAdPageState extends State<MonetagAdPage> {
  late final WebViewController _wc;
  @override
  void initState() {
    super.initState();
    _wc = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse("https://example.com"));
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Iklan")),
      body: WebViewWidget(controller: _wc),
    );
  }
}
