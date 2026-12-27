import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const AzkaFartvApp());
const String adminUser = "@Azka25";
const String adminPass = "Abray1123";
const String adminEmail = "officialabary@gmail.com";

class AzkaFartvApp extends StatelessWidget {
  const AzkaFartvApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, title: 'Azkafartv', theme: ThemeData.dark(), home: const LoginPage());
  }
}

class BgWrapper extends StatelessWidget {
  final Widget child;
  const BgWrapper({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Positioned.fill(child: Image.asset('assets/bg.jpg', fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFF0F0F1A)))),
      Positioned.fill(child: Container(color: Colors.black.withOpacity(0.82))),
      child,
    ]);
  }
}

class LoginPage extends StatefulWidget { const LoginPage({super.key}); @override State<LoginPage> createState() => _LoginPageState(); }
class _LoginPageState extends State<LoginPage> {
  final userC = TextEditingController(); final passC = TextEditingController(); bool obscure = true;
  void _login() {
    if (userC.text.trim() == adminUser && passC.text.trim() == adminPass) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage(isAdmin: true)));
    } else { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Username / Password salah!'))); }
  }
  Future<void> _forgot() async {
    final uri = Uri(scheme: 'mailto', path: adminEmail, query: 'subject=Reset Password Azkafartv&body=Halo, saya lupa password admin Azkafartv. Tolong kirim kode konfirmasi.');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: BgWrapper(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Container(constraints: const BoxConstraints(maxWidth: 360), padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.black.withOpacity(0.65), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.pink.withOpacity(0.5))), child: Column(mainAxisSize: MainAxisSize.min, children: [
      ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.asset('assets/bg.jpg', height: 110, width: double.infinity, fit: BoxFit.cover)),
      const SizedBox(height: 16),
      TextField(controller: userC, decoration: InputDecoration(labelText: 'Username', hintText: '@Azka25', prefixIcon: const Icon(Icons.person), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
      const SizedBox(height: 12),
      TextField(controller: passC, obscureText: obscure, decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock), suffixIcon: IconButton(icon: Icon(obscure ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => obscure = !obscure)), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
      Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _forgot, child: const Text('Lupa Password?'))),
      SizedBox(width: double.infinity, height: 48, child: ElevatedButton(onPressed: _login, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE91E8C), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text('MASUK SEBAGAI ADMIN', style: TextStyle(fontWeight: FontWeight.bold)))),
      const SizedBox(height: 12),
      SizedBox(width: double.infinity, height: 48, child: OutlinedButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage(isAdmin: false))), style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text('MASUK SEBAGAI PENONTON'))),
    ])))))));
  }
}

class HomePage extends StatefulWidget { final bool isAdmin; const HomePage({super.key, required this.isAdmin}); @override State<HomePage> createState() => _HomePageState(); }
class _HomePageState extends State<HomePage> {
  List<Map<String, String>> dramas = [];
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async { final prefs = await SharedPreferences.getInstance(); final raw = prefs.getString('dramas'); if (raw != null) setState(() => dramas = List<Map<String, String>>.from((jsonDecode(raw) as List).map((e) => Map<String, String>.from(e)))); }
  Future<void> _save() async { final prefs = await SharedPreferences.getInstance(); await prefs.setString('dramas', jsonEncode(dramas)); }

  void _showForm({Map<String, String>? old, int? index}) {
    final titleC = TextEditingController(text: old?['title'] ?? '');
    final urlC = TextEditingController(text: old?['url'] ?? '');
    final imgC = TextEditingController(text: old?['image'] ?? '');
    final descC = TextEditingController(text: old?['desc'] ?? '');
    final genreC = TextEditingController(text: old?['genre'] ?? '');
    final epsC = TextEditingController(text: old?['eps'] ?? '');
    final statusC = TextEditingController(text: old?['status'] ?? 'Ongoing');
    showDialog(context: context, builder: (_) => AlertDialog(title: Text(old == null ? 'Tambah Drama Baru' : 'Edit Drama'), content: SingleChildScrollView(child: Column(children: [
      TextField(controller: titleC, decoration: const InputDecoration(labelText: 'Judul Drama *')),
      TextField(controller: urlC, decoration: const InputDecoration(labelText: 'Link Video / Embed *')),
      TextField(controller: imgC, decoration: const InputDecoration(labelText: 'Link Poster')),
      TextField(controller: genreC, decoration: const InputDecoration(labelText: 'Genre')),
      TextField(controller: epsC, decoration: const InputDecoration(labelText: 'Jumlah Episode'), keyboardType: TextInputType.number),
      TextField(controller: statusC, decoration: const InputDecoration(labelText: 'Status (Ongoing / Completed)')),
      TextField(controller: descC, maxLines: 3, decoration: const InputDecoration(labelText: 'Deskripsi / Sinopsis')),
    ])), actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
      ElevatedButton(onPressed: () { if (titleC.text.isEmpty || urlC.text.isEmpty) return; setState(() { final data = {'title': titleC.text, 'url': urlC.text, 'image': imgC.text, 'desc': descC.text, 'genre': genreC.text, 'eps': epsC.text, 'status': statusC.text}; if (index == null) dramas.add(data); else dramas[index] = data; }); _save(); Navigator.pop(context); }, child: const Text('Simpan')),
    ]));
  }

  @override Widget build(BuildContext context) {
    return Scaffold(extendBodyBehindAppBar: true, appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: Text(widget.isAdmin ? 'AZKAFAR.TV - ADMIN' : 'AZKAFAR.TV'), actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage())))]),
      floatingActionButton: widget.isAdmin ? FloatingActionButton(backgroundColor: const Color(0xFFE91E8C), onPressed: () => _showForm(), child: const Icon(Icons.add)) : null,
      body: BgWrapper(child: SafeArea(child: dramas.isEmpty ? Center(child: Text(widget.isAdmin ? 'Belum ada drama.\nKlik + untuk tambah.' : 'Belum ada drama.\nTunggu admin update.', textAlign: TextAlign.center)) : GridView.builder(padding: const EdgeInsets.all(12), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.62, crossAxisSpacing: 10, mainAxisSpacing: 10), itemCount: dramas.length, itemBuilder: (context, i) { final d = dramas[i]; return GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerPage(data: d))), child: Container(decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(14)), child: d['image']!.isNotEmpty ? Image.network(d['image']!, fit: BoxFit.cover, width: double.infinity, errorBuilder: (_, __, ___) => Image.asset('assets/bg.jpg', fit: BoxFit.cover, width: double.infinity)) : Image.asset('assets/bg.jpg', fit: BoxFit.cover, width: double.infinity))), Padding(padding: const EdgeInsets.all(8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(d['title']!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)), Text('${d['genre'] ?? ''} • ${d['eps'] ?? ''} Eps • ${d['status'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.grey)), if (widget.isAdmin) Row(children: [IconButton(icon: const Icon(Icons.edit, size: 18, color: Colors.blue), onPressed: () => _showForm(old: d, index: i)), IconButton(icon: const Icon(Icons.delete, size: 18, color: Colors.red), onPressed: () { setState(() => dramas.removeAt(i)); _save(); })])]))]))); }))));
  }
}

class PlayerPage extends StatefulWidget { final Map<String, String> data; const PlayerPage({super.key, required this.data}); @override State<PlayerPage> createState() => _PlayerPageState(); }
class _PlayerPageState extends State<PlayerPage> {
  VideoPlayerController? _ctrl; WebViewController? _webCtrl; bool isWeb = false;
  @override void initState() { super.initState(); final url = widget.data['url']!; if (url.contains('.mp4') || url.contains('.m3u8') || url.contains('.mkv')) { _ctrl = VideoPlayerController.networkUrl(Uri.parse(url))..initialize().then((_) => setState(() {}))..play(); } else { isWeb = true; _webCtrl = WebViewController()..setJavaScriptMode(JavaScriptMode.unrestricted)..loadRequest(Uri.parse(url)); } }
  @override void dispose() { _ctrl?.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(widget.data['title']!)), body: BgWrapper(child: Column(children: [Expanded(child: isWeb ? (_webCtrl == null ? const Center(child: CircularProgressIndicator()) : WebViewWidget(controller: _webCtrl!)) : (_ctrl == null || !_ctrl!.value.isInitialized ? const Center(child: CircularProgressIndicator()) : Center(child: AspectRatio(aspectRatio: _ctrl!.value.aspectRatio, child: VideoPlayer(_ctrl!))))), Container(width: double.infinity, padding: const EdgeInsets.all(16), color: Colors.black.withOpacity(0.7), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.data['title']!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text('${widget.data['genre'] ?? ''} • ${widget.data['eps'] ?? ''} Episode • ${widget.data['status'] ?? ''}', style: const TextStyle(color: Colors.grey)), const SizedBox(height: 8), Text(widget.data['desc'] ?? 'Tidak ada deskripsi.', style: const TextStyle(fontSize: 13)), if (!isWeb && _ctrl != null && _ctrl!.value.isInitialized) Padding(padding: const EdgeInsets.only(top: 12), child: ElevatedButton.icon(onPressed: () => setState(() => _ctrl!.value.isPlaying ? _ctrl!.pause() : _ctrl!.play()), icon: Icon(_ctrl!.value.isPlaying ? Icons.pause : Icons.play_arrow), label: Text(_ctrl!.value.isPlaying ? 'Pause' : 'Play')))])) ])));
  }
}
