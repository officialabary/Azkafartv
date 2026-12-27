import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:math';
import 'dart:io';

const String kAdminEmail = 'officialabary@gmail.com';
const String kMonetagLink = 'https://uplcm.com/4/12580360';
const int kTotalEpisode = 100;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class VideoModel {
  String id; String title; String thumbnail; String videoUrl; String category; String episode; int durationSec; int epNum;
  VideoModel({required this.id, required this.title, required this.thumbnail, required this.videoUrl, required this.category, this.episode = '', this.durationSec = 0, this.epNum = 1});
  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'thumbnail': thumbnail, 'videoUrl': videoUrl, 'category': category, 'episode': episode, 'durationSec': durationSec, 'epNum': epNum};
  factory VideoModel.fromJson(Map<String, dynamic> j) => VideoModel(id: j['id'] ?? '', title: j['title'] ?? '', thumbnail: j['thumbnail'] ?? '', videoUrl: j['videoUrl'] ?? '', category: j['category'] ?? 'Drama 1', episode: j['episode'] ?? '', durationSec: j['durationSec'] ?? 0, epNum: j['epNum'] ?? 1);
  String get durationText { final m = durationSec ~/ 60; final s = durationSec % 60; return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}'; }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, title: 'AzkaFar TV', theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black), home: const ViewerHomePage());
  }
}

// ================= PENONTON - SEMUA PINDAH WAJIB IKLAN =================
class ViewerHomePage extends StatefulWidget {
  const ViewerHomePage({super.key});
  @override
  State<ViewerHomePage> createState() => _ViewerHomePageState();
}

class _ViewerHomePageState extends State<ViewerHomePage> {
  List<VideoModel> videos = [];
  int current = 0;
  int tab = 0;
  Set<String> liked = {};
  Set<String> followed = {};
  Set<String> unlocked = {'1'};
  bool _adInProgress = false;

  @override
  void initState() { super.initState(); _load(); _loadUnlocked(); }

  Future<void> _loadUnlocked() async {
    final prefs = await SharedPreferences.getInstance();
    unlocked = (prefs.getStringList('unlocked') ?? ['1']).toSet();
    if (!unlocked.contains('1')) unlocked.add('1');
    setState(() {});
  }

  Future<void> _saveUnlocked() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('unlocked', unlocked.toList());
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('videos');
    if (raw == null) {
      videos = List.generate(kTotalEpisode, (i) => VideoModel(id: '${i + 1}', title: 'DI HINA MANTAN DI BALAS TAKDIR', thumbnail: 'https://picsum.photos/600/900?${i + 1}', videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4', category: 'DI HINA MANTAN DI BALAS TAKDIR', episode: 'Ep ${i + 1}', durationSec: 120, epNum: i + 1));
      await prefs.setString('videos', jsonEncode(videos.map((e) => e.toJson()).toList()));
    } else {
      final list = jsonDecode(raw) as List;
      videos = list.map((e) => VideoModel.fromJson(e)).toList();
      videos.sort((a, b) => a.epNum.compareTo(b.epNum));
    }
    setState(() {});
  }

  bool _isLocked(VideoModel v) => v.epNum != 1 && !unlocked.contains('${v.epNum}');

  // SATU-SATUNYA JALAN PINDAH EPISODE - SEMUA LEWAT SINI, SEMUA WAJIB IKLAN
  void _tryGoToIndex(int index) {
    if (index < 0 || index >= videos.length) return;
    final v = videos[index];
    if (!_isLocked(v)) { setState(() => current = index); return; }
    if (_adInProgress) return;
    showDialog(context: context, barrierDismissible: false, builder: (_) => AlertDialog(
      backgroundColor: const Color(0xFF1A1A2E),
      title: Text('🔒 Ep ${v.epNum} Terkunci'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Ep ${v.epNum} dari 100 terkunci.\nWajib nonton iklan dulu baru bisa lanjut!', textAlign: TextAlign.center),
        const SizedBox(height: 12),
        const Text('💰 1 Iklan = 1 Episode Kebuka • Dukung AzkaFar TV', style: TextStyle(color: Colors.grey, fontSize: 12)),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          onPressed: () { Navigator.pop(context); _showMonetagAd(v); },
          child: const Text('📺 Tonton Iklan & Buka Kunci'),
        ),
      ],
    ));
  }

  void _showMonetagAd(VideoModel v) async {
    if (_adInProgress) return;
    _adInProgress = true;
    await launchUrl(Uri.parse(kMonetagLink), mode: LaunchMode.externalApplication);
    if (!mounted) { _adInProgress = false; return; }
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('⏳ Nonton iklan sampe abis... Balik ke app, kunci kebuka otomatis...'), duration: Duration(seconds: 5)));
    await Future.delayed(const Duration(seconds: 15));
    setState(() { unlocked.add('${v.epNum}'); current = videos.indexWhere((e) => e.id == v.id); });
    await _saveUnlocked();
    _adInProgress = false;
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('✅ Ep ${v.epNum} kebuka! Auto lanjut nonton 🔥 (${unlocked.length}/100 kebuka)')));
  }

  // DIPANGGIL PAS VIDEO ABIS - TUTUP PLAYER DULU, BARU PAKSA IKLAN
  void _onVideoFinished() async {
    // Tutup halaman player dulu biar penonton balik ke feed
    if (Navigator.canPop(context)) Navigator.pop(context);
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    if (current < videos.length - 1) {
      // WAJIB IKLAN - GA BISA LANGSUNG PINDAH
      _tryGoToIndex(current + 1);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('🎉 Udah tamat 100 episode!')));
    }
  }

  Widget _thumb(VideoModel v) {
    if (v.thumbnail.startsWith('http')) return Image.network(v.thumbnail, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.movie));
    if (v.thumbnail.startsWith('/')) return Image.file(File(v.thumbnail), fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.movie));
    return const Icon(Icons.movie);
  }

  void _showEpisodes() {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: const Color(0xFF1A1A2E), shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (_) => Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('📺 Semua Episode 1-100 - ${videos.isNotEmpty ? videos[current].category : ''}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text('Ep 1 Gratis • Ep 2-100 Wajib Iklan • Udah kebuka: ${unlocked.length}/100', style: const TextStyle(color: Colors.grey, fontSize: 12)),
      const SizedBox(height: 14),
      Expanded(child: GridView.builder(gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 1.4), itemCount: videos.length, itemBuilder: (_, i) {
        final v = videos[i];
        final locked = _isLocked(v);
        return GestureDetector(onTap: () { Navigator.pop(context); _tryGoToIndex(i); }, child: Container(decoration: BoxDecoration(color: current == i ? Colors.pink : locked ? Colors.grey.shade800 : const Color(0xFF2A2A4A), borderRadius: BorderRadius.circular(10)), alignment: Alignment.center, child: Text(locked ? '🔒 ${v.epNum}' : 'Ep ${v.epNum}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))));
      })),
      const SizedBox(height: 8),
      const Center(child: Text('100 Episode • Tiap pindah episode wajib nonton iklan 🔥', textAlign: TextAlign.center, style: TextStyle(color: Colors.purpleAccent))),
      const SizedBox(height: 6),
      const Center(child: Text('AZKAFAR.TV\n© 2026 AZKAFAR.TV', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 18, fontWeight: FontWeight.bold))),
    ])));
  }

  @override
  Widget build(BuildContext context) {
    if (videos.isEmpty) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final v = videos[current];
    final isLocked = _isLocked(v);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(children: [
        SafeArea(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), child: Row(children: [
          const Text('▶ AZKAFAR', style: TextStyle(color: Colors.lightBlueAccent, fontSize: 22, fontWeight: FontWeight.bold)),
          const Text('.TV', style: TextStyle(color: Colors.pink, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(width: 12),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(20)), child: const Row(children: [Icon(Icons.play_arrow, size: 16), Text('YouTube', style: TextStyle(fontWeight: FontWeight.bold))])),
          const SizedBox(width: 8),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Colors.purple, Colors.pink]), borderRadius: BorderRadius.circular(20)), child: const Text('✓ SERBA\nGRATIS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
        ]))),
        Expanded(child: GestureDetector(
          onVerticalDragEnd: (d) {
            if (d.primaryVelocity! < 0 && current < videos.length - 1) _tryGoToIndex(current + 1);
            if (d.primaryVelocity! > 0 && current > 0) {
              // Mundur ke episode sebelumnya yang udah kebuka juga tetep cek kunci
              _tryGoToIndex(current - 1);
            }
          },
          onTap: () {
            if (isLocked) { _tryGoToIndex(current); return; }
            Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPlayerPage(video: v, onFinished: _onVideoFinished)));
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
            child: ClipRRect(borderRadius: BorderRadius.circular(20), child: Stack(children: [
              Positioned.fill(child: _thumb(v)),
              if (isLocked) Container(color: Colors.black60, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.lock, size: 60, color: Colors.white), const SizedBox(height: 8), Text('Ep ${v.epNum} / 100 Terkunci', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text('Wajib nonton iklan dulu • Udah kebuka: ${unlocked.length}/100', style: const TextStyle(color: Colors.white70)), const SizedBox(height: 12), ElevatedButton.icon(onPressed: () => _tryGoToIndex(current), icon: const Icon(Icons.play_arrow), label: const Text('Tonton Iklan Buat Buka Kunci'), style: ElevatedButton.styleFrom(backgroundColor: Colors.green))]))),
              if (!isLocked) const Center(child: CircleAvatar(radius: 42, backgroundColor: Colors.white70, child: Icon(Icons.play_arrow, size: 50, color: Colors.black))),
              Positioned(right: 10, bottom: 110, child: Column(children: [
                GestureDetector(onTap: () => setState(() { followed.contains(v.id) ? followed.remove(v.id) : followed.add(v.id); }), child: Column(children: [const CircleAvatar(radius: 26, backgroundColor: Colors.grey), Container(margin: const EdgeInsets.only(top: 2), decoration: BoxDecoration(color: followed.contains(v.id) ? Colors.green : Colors.red, shape: BoxShape.circle), child: Icon(followed.contains(v.id) ? Icons.check : Icons.add, size: 16)), const Text('Follow', style: TextStyle(fontSize: 11))])),
                const SizedBox(height: 14),
                GestureDetector(onTap: () => setState(() { liked.contains(v.id) ? liked.remove(v.id) : liked.add(v.id); }), child: Column(children: [Icon(Icons.favorite, size: 38, color: liked.contains(v.id) ? Colors.red : Colors.white), const Text('2.423', style: TextStyle(fontWeight: FontWeight.bold))])),
                const SizedBox(height: 12),
                const Column(children: [Icon(Icons.chat_bubble, size: 34), Text('52', style: TextStyle(fontWeight: FontWeight.bold))]),
                const SizedBox(height: 12),
                const Column(children: [Icon(Icons.bookmark, size: 34), Text('162', style: TextStyle(fontWeight: FontWeight.bold))]),
                const SizedBox(height: 12),
                const Column(children: [Icon(Icons.share, size: 34), Text('43', style: TextStyle(fontWeight: FontWeight.bold))]),
              ])),
              Positioned(left: 12, right: 70, bottom: 12, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('@azkafar.tv', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('${v.title} - Ep ${v.epNum} • ${v.durationText} 🔥 #dramashort #fyp', maxLines: 2, style: const TextStyle(fontSize: 14)),
                const SizedBox(height: 8),
                GestureDetector(onTap: _showEpisodes, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)), child: Text('🎬 Lagi muter: Ep ${v.epNum} / 100 • ${videos.length} Episode • ⚙️ Kualitas', style: const TextStyle(fontSize: 12)))),
              ])),
            ])),
          ),
        )),
        const SizedBox(height: 8),
        Container(color: const Color(0xFF1A0B2E), padding: const EdgeInsets.symmetric(vertical: 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _navItem('🏠', 'Beranda', 0, () {}),
          _navItem('▶️', 'YouTube', 1, () => launchUrl(Uri.parse('https://youtube.com/@azkafar.tv'))),
          _navItem('➕', 'Upload', 2, () async { final ok = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const AdminLoginPage())); if (ok == true) { await _load(); if (!mounted) return; Navigator.push(context, MaterialPageRoute(builder: (_) => AdminDashboardPage(videos: videos, onChanged: _load))); } }),
          _navItem('💬', 'Inbox', 3, () {}),
          _navItem('👤', 'Profil', 4, () async { final ok = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const AdminLoginPage())); if (ok == true) { await _load(); if (!mounted) return; Navigator.push(context, MaterialPageRoute(builder: (_) => AdminDashboardPage(videos: videos, onChanged: _load))); } }),
        ])),
      ]),
    );
  }

  Widget _navItem(String icon, String label, int idx, VoidCallback onTap) {
    return GestureDetector(onTap: () { setState(() => tab = idx); onTap(); }, child: Column(children: [Text(icon, style: const TextStyle(fontSize: 24)), Text(label, style: TextStyle(color: tab == idx ? Colors.pink : Colors.white, fontSize: 11))]));
  }
}

// ================= ADMIN LOGIN =================
class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});
  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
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
    return Scaffold(appBar: AppBar(title: const Text('Login Admin')), body: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
      ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset('assets/icon.png', width: 100, height: 100)),
      const SizedBox(height: 16),
      const Text('Khusus Admin', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 24),
      TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder(), prefixIcon: Icon(Icons.email))),
      const SizedBox(height: 16),
      TextField(controller: _pass, obscureText: true, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock))),
      Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordPage())), child: const Text('Lupa Password?'))),
      const SizedBox(height: 8),
      SizedBox(width: double.infinity, height: 48, child: ElevatedButton(onPressed: _login, child: const Text('Login Admin'))),
      const SizedBox(height: 12),
      const Text('Email admin: officialabary@gmail.com\nPassword awal: admin123', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
    ])));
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
  int _step = 1;
  Future<void> _sendCode() async {
    if (_email.text.trim() != kAdminEmail) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email ini bukan admin'))); return; }
    final code = (100000 + Random().nextInt(900000)).toString();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('resetCode', code);
    setState(() => _step = 2);
    await launchUrl(Uri.parse('mailto:$kAdminEmail?subject=Kode Reset AzkaFar TV&body=Kode reset password kamu: $code'));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Kode dikirim ke $kAdminEmail. Kode: $code')));
  }

  Future<void> _verify() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('resetCode');
    if (_code.text.trim() == saved && _newPass.text.trim().length >= 4) {
      await prefs.setString('adminPass', _newPass.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password baru berhasil')));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kode salah / password min 4 karakter')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Lupa Password')), body: Padding(padding: const EdgeInsets.all(24), child: _step == 1 ? Column(children: [const Text('Masukkan email admin, kode reset akan dikirim ke email tersebut.'), const SizedBox(height: 16), TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email Admin', border: OutlineInputBorder())), const SizedBox(height: 16), SizedBox(width: double.infinity, height: 48, child: ElevatedButton(onPressed: _sendCode, child: const Text('Kirim Kode')))]) : Column(children: [Text('Kode dikirim ke ${_email.text}'), const SizedBox(height: 16), TextField(controller: _code, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Kode 6 Digit', border: OutlineInputBorder())), const SizedBox(height: 16), TextField(controller: _newPass, obscureText: true, decoration: const InputDecoration(labelText: 'Password Baru', border: OutlineInputBorder())), const SizedBox(height: 16), SizedBox(width: double.infinity, height: 48, child: ElevatedButton(onPressed: _verify, child: const Text('Buat Password Baru')))])));
  }
}

// ================= ADMIN - TANPA BATAS =================
class AdminDashboardPage extends StatefulWidget {
  final List<VideoModel> videos; final VoidCallback onChanged;
  const AdminDashboardPage({super.key, required this.videos, required this.onChanged});
  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  Future<void> _save(List<VideoModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('videos', jsonEncode(list.map((e) => e.toJson()).toList()));
    widget.onChanged(); setState(() {});
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isAdmin', false);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const ViewerHomePage()), (_) => false);
  }

  void _showForm({VideoModel? edit}) {
    final title = TextEditingController(text: edit?.title ?? '');
    final cat = TextEditingController(text: edit?.category ?? 'DI HINA MANTAN DI BALAS TAKDIR');
    final epCtrl = TextEditingController(text: edit != null ? '${edit.epNum}' : '${widget.videos.length + 1}');
    String thumbPath = edit?.thumbnail ?? '';
    String videoPath = edit?.videoUrl ?? '';
    int durationSec = edit?.durationSec ?? 0;
    bool picking = false;

    showDialog(context: context, barrierDismissible: false, builder: (ctx) => StatefulBuilder(builder: (ctx, setD) => AlertDialog(
      title: Text(edit == null ? 'Upload Klip Baru (Max 2 Menit)' : 'Edit Video'),
      content: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('1. Judul', style: TextStyle(fontWeight: FontWeight.bold)),
        TextField(controller: title, decoration: const InputDecoration(hintText: 'Cth: Di Hina Mantan Di Balas Takdir')),
        const SizedBox(height: 12),
        const Text('2. Drama / Kategori', style: TextStyle(fontWeight: FontWeight.bold)),
        TextField(controller: cat, decoration: const InputDecoration(hintText: 'Cth: Drama 1 / AMIRA')),
        const SizedBox(height: 12),
        const Text('3. Nomor Episode (1-100, Tanpa Batas Drama)', style: TextStyle(fontWeight: FontWeight.bold)),
        TextField(controller: epCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Cth: 1 sampai 100')),
        const SizedBox(height: 12),
        const Text('4. Video Klip - Max 2:00 Menit, Upload Tanpa Batas', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Container(width: double.infinity, padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(videoPath.isEmpty ? 'Belum ada video dipilih' : videoPath.split('/').last),
          if (durationSec > 0) Text('Durasi: ${durationSec ~/ 60}:${(durationSec % 60).toString().padLeft(2, '0')} / 02:00', style: TextStyle(color: durationSec <= 120 ? Colors.greenAccent : Colors.redAccent)),
          const SizedBox(height: 8),
          ElevatedButton.icon(onPressed: picking ? null : () async {
            setD(() => picking = true);
            final res = await FilePicker.platform.pickFiles(type: FileType.video);
            if (res != null && res.files.single.path != null) {
              final path = res.files.single.path!;
              final vc = VideoPlayerController.file(File(path));
              await vc.initialize();
              final dur = vc.value.duration.inSeconds;
              await vc.dispose();
              if (dur > 120) {
                if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Video ${dur ~/ 60}:${(dur % 60).toString().padLeft(2, '0')} kepanjangan! Max 2:00. Potong dulu jadi 2 menit.')));
              } else {
                setD(() { videoPath = path; durationSec = dur; });
              }
            }
            setD(() => picking = false);
          }, icon: const Icon(Icons.videocam), label: Text(picking ? 'Cek Durasi...' : 'Pilih Video Dari Galeri')),
        ])),
        const SizedBox(height: 12),
        const Text('5. Thumbnail Video', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Container(width: double.infinity, padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)), child: Column(children: [
          if (thumbPath.isNotEmpty) ClipRRect(borderRadius: BorderRadius.circular(10), child: thumbPath.startsWith('http') ? Image.network(thumbPath, height: 120, fit: BoxFit.cover) : Image.file(File(thumbPath), height: 120, fit: BoxFit.cover)),
          const SizedBox(height: 8),
          Row(children: [Expanded(child: ElevatedButton.icon(onPressed: () async { final x = await ImagePicker().pickImage(source: ImageSource.gallery); if (x != null) setD(() => thumbPath = x.path); }, icon: const Icon(Icons.photo), label: const Text('Ganti Thumbnail'))), const SizedBox(width: 8), Expanded(child: OutlinedButton(onPressed: () => setD(() => thumbPath = 'https://picsum.photos/400/225'), child: const Text('Acak')))]),
        ])),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
        ElevatedButton(onPressed: () async {
          final epNum = int.tryParse(epCtrl.text.trim()) ?? 1;
          if (title.text.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Judul wajib diisi'))); return; }
          if (videoPath.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih video dulu'))); return; }
          if (durationSec > 120) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Video max 2 menit!'))); return; }
          final list = List<VideoModel>.from(widget.videos);
          if (edit == null) { list.add(VideoModel(id: DateTime.now().millisecondsSinceEpoch.toString(), title: title.text, thumbnail: thumbPath.isEmpty ? 'https://picsum.photos/400/225' : thumbPath, videoUrl: videoPath, category: cat.text, episode: 'Ep $epNum', durationSec: durationSec, epNum: epNum)); } else { final idx = list.indexWhere((e) => e.id == edit.id); list[idx] = VideoModel(id: edit.id, title: title.text, thumbnail: thumbPath, videoUrl: videoPath, category: cat.text, episode: 'Ep $epNum', durationSec: durationSec, epNum: epNum); }
          list.sort((a, b) => a.epNum.compareTo(b.epNum));
          await _save(list);
          if (!mounted) return;
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ep $epNum berhasil disimpan - Admin Tanpa Batas')));
        }, child: const Text('Simpan')),
      ],
    )));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), child: Row(children: [const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('AZKAFAR.TV', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), Text('Login sebagai officialabary@gmail.com', style: TextStyle(color: Colors.white70, fontSize: 13))])), ElevatedButton(onPressed: _logout, style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: const Text('Logout', style: TextStyle(color: Colors.white)))])),
        Padding(padding: const EdgeInsets.all(16), child: Text('Daftar Video (${widget.videos.length}) • Admin Tanpa Batas', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(children: [Expanded(child: ElevatedButton(onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const ViewerHomePage()), (_) => false), style: ElevatedButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: const Text('← Lihat Web Utama', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))), const SizedBox(width: 10), Expanded(child: ElevatedButton(onPressed: () => _showForm(), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00B4D8), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: const Text('➕ Upload Klip 2 Menit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))))])),
        const SizedBox(height: 12),
        Expanded(child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: widget.videos.length, itemBuilder: (_, i) {
          final v = widget.videos[i];
          final locked = v.epNum != 1;
          return Container(margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(18)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(borderRadius: BorderRadius.circular(12), child: Container(width: 110, height: 130, color: const Color(0xFF2A2A2A), child: v.thumbnail.startsWith('http') ? Image.network(v.thumbnail, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Center(child: Text('🎬', style: TextStyle(fontSize: 40)))) : v.thumbnail.startsWith('/') ? Image.file(File(v.thumbnail), fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Center(child: Text('🎬', style: TextStyle(fontSize: 40)))) : const Center(child: Text('🎬', style: TextStyle(fontSize: 40))))),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(v.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold), maxLines: 3),
              const SizedBox(height: 4),
              Text('${v.category} • Ep ${v.epNum} / 100 • ${v.durationText} • ${locked ? '🔒 Kunci Iklan' : '🆓 Gratis'}', style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 12),
              Row(children: [Expanded(child: ElevatedButton(onPressed: () => _showForm(edit: v), style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text('✏️ Edit', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)))), const SizedBox(width: 8), Expanded(child: ElevatedButton(onPressed: () async { final list = List<VideoModel>.from(widget.videos)..removeAt(i); await _save(list); }, style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text('🗑️ Hapus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))))]),
            ])),
          ]));
        })),
      ])),
      floatingActionButton: FloatingActionButton(backgroundColor: Colors.red, onPressed: () => _showForm(), child: const Icon(Icons.add, color: Colors.white)),
    );
  }
}

// ================= VIDEO PLAYER =================
class VideoPlayerPage extends StatefulWidget {
  final VideoModel video; final VoidCallback? onFinished;
  const VideoPlayerPage({super.key, required this.video, this.onFinished});
  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late VideoPlayerController _vc;
  ChewieController? _chewie;
  bool _called = false;
  @override
  void initState() {
    super.initState();
    _vc = widget.video.videoUrl.startsWith('http') ? VideoPlayerController.networkUrl(Uri.parse(widget.video.videoUrl)) : VideoPlayerController.file(File(widget.video.videoUrl));
    _vc.initialize().then((_) { setState(() { _chewie = ChewieController(videoPlayerController: _vc, autoPlay: true); }); });
    _vc.addListener(() {
      if (!_called && _vc.value.duration.inSeconds > 0 && _vc.value.position >= _vc.value.duration) {
        _called = true;
        widget.onFinished?.call();
      }
    });
  }

  @override
  void dispose() { _vc.dispose(); _chewie?.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text('${widget.video.title} - Ep ${widget.video.epNum} / 100')), body: Center(child: _chewie != null ? Chewie(controller: _chewie!) : const CircularProgressIndicator()));
  }
}
