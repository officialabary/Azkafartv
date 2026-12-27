import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'dart:math';

const String kAdminEmail = 'officialabary@gmail.com';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class VideoModel {
  String id;
  String title;
  String thumbnail;
  String videoUrl;
  String category;
  VideoModel({required this.id, required this.title, required this.thumbnail, required this.videoUrl, required this.category});
  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'thumbnail': thumbnail, 'videoUrl': videoUrl, 'category': category};
  factory VideoModel.fromJson(Map<String, dynamic> j) => VideoModel(id: j['id'] ?? '', title: j['title'] ?? '', thumbnail: j['thumbnail'] ?? '', videoUrl: j['videoUrl'] ?? '', category: j['category'] ?? 'Film');
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AzkaFar TV',
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF0F0F0F)),
      home: const ViewerHomePage(),
    );
  }
}

// ================= VIEWER - LANGSUNG NONTON =================
class ViewerHomePage extends StatefulWidget {
  const ViewerHomePage({super.key});
  @override
  State<ViewerHomePage> createState() => _ViewerHomePageState();
}

class _ViewerHomePageState extends State<ViewerHomePage> {
  List<VideoModel> videos = [];
  String filter = 'Semua';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('videos');
    if (raw == null) {
      videos = [
        VideoModel(id: '1', title: 'Big Buck Bunny - Contoh Film', thumbnail: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/BigBuckBunny.jpg', videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4', category: 'Film'),
        VideoModel(id: '2', title: 'Live TV Contoh', thumbnail: 'https://picsum.photos/400/225?1', videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4', category: 'Live'),
      ];
      await prefs.setString('videos', jsonEncode(videos.map((e) => e.toJson()).toList()));
    } else {
      final list = jsonDecode(raw) as List;
      videos = list.map((e) => VideoModel.fromJson(e)).toList();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final filtered = filter == 'Semua' ? videos : videos.where((v) => v.category == filter).toList();
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [Image.asset('assets/icon.png', width: 32, height: 32), const SizedBox(width: 8), const Text('AzkaFar TV')]),
        backgroundColor: Colors.red,
        actions: [
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            onPressed: () async {
              final isAdmin = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const AdminLoginPage()));
              if (isAdmin == true) {
                await _load();
                if (!mounted) return;
                Navigator.push(context, MaterialPageRoute(builder: (_) => AdminDashboardPage(videos: videos, onChanged: _load)));
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(8),
            child: Row(
              children: ['Semua', 'Film', 'Live', 'Series'].map((c) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(label: Text(c), selected: filter == c, onSelected: (_) => setState(() => filter = c)),
              )).toList(),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('Belum ada video'))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final v = filtered[i];
                      return Card(
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(v.thumbnail, width: 100, height: 60, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.movie, size: 60)),
                          ),
                          title: Text(v.title, maxLines: 2),
                          subtitle: Text(v.category),
                          trailing: const Icon(Icons.play_circle_fill, color: Colors.red, size: 36),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPlayerPage(video: v))),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ================= ADMIN LOGIN + LUPA PASSWORD =================
class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});
  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;

  Future<void> _login() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPass = prefs.getString('adminPass') ?? 'admin123';
    if (_email.text.trim() == kAdminEmail && _pass.text.trim() == savedPass) {
      await prefs.setBool('isAdmin', true);
      if (!mounted) return;
      Navigator.pop(context, true);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email / Password salah')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login Admin')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset('assets/icon.png', width: 100, height: 100)),
            const SizedBox(height: 16),
            const Text('Khusus Admin', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder(), prefixIcon: Icon(Icons.email))),
            const SizedBox(height: 16),
            TextField(controller: _pass, obscureText: true, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock))),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordPage())),
                child: const Text('Lupa Password?'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, height: 48, child: ElevatedButton(onPressed: _loading ? null : _login, child: const Text('Login Admin'))),
            const SizedBox(height: 12),
            const Text('Email admin: officialabary@gmail.com\nPassword awal: admin123', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});
  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _newPass = TextEditingController();
  String? _sentCode;
  int _step = 1;

  Future<void> _sendCode() async {
    if (_email.text.trim() != kAdminEmail) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email ini bukan admin')));
      return;
    }
    final code = (100000 + Random().nextInt(900000)).toString();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('resetCode', code);
    setState(() { _sentCode = code; _step = 2; });
    final uri = Uri.parse('mailto:$kAdminEmail?subject=Kode Reset AzkaFar TV&body=Kode reset password kamu: $code');
    await launchUrl(uri);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Kode dikirim ke $kAdminEmail. Kode: $code (demo, cek Gmail)')));
  }

  Future<void> _verifyAndReset() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('resetCode');
    if (_code.text.trim() == saved && _newPass.text.trim().length >= 4) {
      await prefs.setString('adminPass', _newPass.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password baru berhasil disimpan')));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kode salah / password min 4 karakter')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lupa Password')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _step == 1
            ? Column(children: [
                const Text('Masukkan email admin, kode reset akan dikirim ke email tersebut.'),
                const SizedBox(height: 16),
                TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email Admin', border: OutlineInputBorder())),
                const SizedBox(height: 16),
                SizedBox(width: double.infinity, height: 48, child: ElevatedButton(onPressed: _sendCode, child: const Text('Kirim Kode'))),
              ])
            : Column(children: [
                Text('Kode dikirim ke ${_email.text}'),
                const SizedBox(height: 16),
                TextField(controller: _code, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Kode 6 Digit', border: OutlineInputBorder())),
                const SizedBox(height: 16),
                TextField(controller: _newPass, obscureText: true, decoration: const InputDecoration(labelText: 'Password Baru', border: OutlineInputBorder())),
                const SizedBox(height: 16),
                SizedBox(width: double.infinity, height: 48, child: ElevatedButton(onPressed: _verifyAndReset, child: const Text('Buat Password Baru'))),
              ]),
      ),
    );
  }
}

// ================= ADMIN DASHBOARD - CRUD =================
class AdminDashboardPage extends StatefulWidget {
  final List<VideoModel> videos;
  final VoidCallback onChanged;
  const AdminDashboardPage({super.key, required this.videos, required this.onChanged});
  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  Future<void> _save(List<VideoModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('videos', jsonEncode(list.map((e) => e.toJson()).toList()));
    widget.onChanged();
    setState(() {});
  }

  void _showForm({VideoModel? edit}) {
    final title = TextEditingController(text: edit?.title ?? '');
    final thumb = TextEditingController(text: edit?.thumbnail ?? '');
    final url = TextEditingController(text: edit?.videoUrl ?? '');
    String cat = edit?.category ?? 'Film';
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(edit == null ? 'Tambah Video' : 'Edit Video'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: title, decoration: const InputDecoration(labelText: 'Judul Film / Video')),
              const SizedBox(height: 12),
              TextField(controller: thumb, decoration: const InputDecoration(labelText: 'Link Thumbnail (URL gambar)')),
              const SizedBox(height: 12),
              TextField(controller: url, decoration: const InputDecoration(labelText: 'Link Video (mp4 / m3u8)')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(value: cat, items: ['Film', 'Live', 'Series'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => cat = v!),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (title.text.isEmpty || url.text.isEmpty) return;
              final list = List<VideoModel>.from(widget.videos);
              if (edit == null) {
                list.add(VideoModel(id: DateTime.now().millisecondsSinceEpoch.toString(), title: title.text, thumbnail: thumb.text.isEmpty ? 'https://picsum.photos/400/225' : thumb.text, videoUrl: url.text, category: cat));
              } else {
                final idx = list.indexWhere((e) => e.id == edit.id);
                list[idx] = VideoModel(id: edit.id, title: title.text, thumbnail: thumb.text, videoUrl: url.text, category: cat);
              }
              await _save(list);
              if (!mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Admin'), backgroundColor: Colors.red),
      body: ListView.builder(
        itemCount: widget.videos.length,
        itemBuilder: (_, i) {
          final v = widget.videos[i];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              leading: Image.network(v.thumbnail, width: 80, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.movie)),
              title: Text(v.title),
              subtitle: Text(v.category),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showForm(edit: v)),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    final list = List<VideoModel>.from(widget.videos)..removeAt(i);
                    await _save(list);
                  },
                ),
              ]),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(onPressed: () => _showForm(), child: const Icon(Icons.add)),
    );
  }
}

// ================= VIDEO PLAYER =================
class VideoPlayerPage extends StatefulWidget {
  final VideoModel video;
  const VideoPlayerPage({super.key, required this.video});
  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late VideoPlayerController _vc;
  ChewieController? _chewie;
  @override
  void initState() {
    super.initState();
    _vc = VideoPlayerController.networkUrl(Uri.parse(widget.video.videoUrl))
      ..initialize().then((_) {
        setState(() {
          _chewie = ChewieController(videoPlayerController: _vc, autoPlay: true);
        });
      });
  }

  @override
  void dispose() {
    _vc.dispose();
    _chewie?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.video.title)),
      body: Center(child: _chewie != null ? Chewie(controller: _chewie!) : const CircularProgressIndicator()),
    );
  }
}
