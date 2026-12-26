import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

// === SETTING LU, JIR! GANTI DISINI AJA ===
String ADMIN_USER = "azkaadmin";
String ADMIN_PASS = "azka123";
const String ADMIN_EMAIL = "officialabary@gmail.com";
const String MONETAG_LINK = "https://uplcm.com/4/12565461";
String _otpCode = "";

void main() => runApp(AzkaApp());

class AzkaApp extends StatelessWidget {
  @override Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black), home: HomePage());
  }
}

class Episode { String title; String video; Episode({required this.title, required this.video}); Map<String,dynamic> toJson()=>{"title":title,"video":video}; factory Episode.fromJson(Map<String,dynamic> j)=>Episode(title:j["title"]??"",video:j["video"]??""); }
class Drama { String title; String synopsis; String poster; List<Episode> episodes; Drama({required this.title, required this.synopsis, required this.poster, required this.episodes}); Map<String,dynamic> toJson()=>{"title":title,"synopsis":synopsis,"poster":poster,"episodes":episodes.map((e)=>e.toJson()).toList()}; factory Drama.fromJson(Map<String,dynamic> j)=>Drama(title:j["title"]??"",synopsis:j["synopsis"]??"",poster:j["poster"]??"",episodes:((j["episodes"]??[]) as List).map((e)=>Episode.fromJson(e)).toList()); }

class HomePage extends StatefulWidget { @override _HomePageState createState()=>_HomePageState(); }
class _HomePageState extends State<HomePage> {
  List<Drama> dramas=[]; bool isAdmin=false;
  @override void initState(){ super.initState(); _load(); }
  Future<void> _load() async { final p=await SharedPreferences.getInstance(); final s=p.getString("dramas"); if(s!=null){ setState(()=>dramas=(jsonDecode(s) as List).map((e)=>Drama.fromJson(e)).toList()); } else { setState(()=>dramas=[Drama(title:"Queen of Tears",synopsis:"Drama Korea romantis.",poster:"https://picsum.photos/400/600?1",episodes:[Episode(title:"Episode 1",video:"https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4"),Episode(title:"Episode 2",video:"https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4")])]); } }
  Future<void> _save() async { final p=await SharedPreferences.getInstance(); await p.setString("dramas",jsonEncode(dramas.map((e)=>e.toJson()).toList())); }

  void _login() async {
    final uC=TextEditingController(); final pC=TextEditingController();
    final res=await showDialog<String>(context:context,builder:(c)=>AlertDialog(title:Text("Login Admin"),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:uC,decoration:InputDecoration(labelText:"Username")),TextField(controller:pC,decoration:InputDecoration(labelText:"Password"),obscureText:true),SizedBox(height:10),TextButton(onPressed:()=>Navigator.pop(c,"forgot"),child:Text("Lupa Password? Minta OTP ke Email"))]),actions:[TextButton(onPressed:()=>Navigator.pop(c,"cancel"),child:Text("Batal")),ElevatedButton(onPressed:()=>Navigator.pop(c,"login"),child:Text("Login"))]));
    if(res=="forgot"){ _forgot(); return; }
    if(res=="login"){ if(uC.text==ADMIN_USER && pC.text==ADMIN_PASS){ setState(()=>isAdmin=true); final ch=await Navigator.push(context,MaterialPageRoute(builder:(_)=>AdminPage(dramas:dramas))); if(ch==true){ _save(); setState((){}); } } else { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text("Username / Password salah!"))); } }
  }

  void _forgot() async {
    final eC=TextEditingController();
    final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text("Lupa Password"),content:Column(mainAxisSize:MainAxisSize.min,children:[Text("Masukin email admin lu:"),TextField(controller:eC,decoration:InputDecoration(hintText:"officialabary@gmail.com"))]),actions:[ElevatedButton(onPressed:()=>Navigator.pop(c,true),child:Text("Kirim OTP"))]));
    if(ok==true){
      if(eC.text.trim().toLowerCase()!=ADMIN_EMAIL){ ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text("Email bukan email admin!"))); return; }
      _otpCode=(100000+Random().nextInt(900000)).toString();
      // NOTE: Untuk kirim beneran ke email, hubungkan ke EmailJS / Firebase. Untuk sekarang OTP ditampilkan buat tes.
      final oC=TextEditingController(); final nC=TextEditingController();
      final ok2=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text("OTP Terkirim ke $ADMIN_EMAIL"),content:Column(mainAxisSize:MainAxisSize.min,children:[Text("KODE OTP BUAT TES (nanti dikirim via email): $_otpCode",style:TextStyle(color:Colors.red,fontWeight:FontWeight.bold)),TextField(controller:oC,decoration:InputDecoration(labelText:"Masukin Kode OTP")),TextField(controller:nC,decoration:InputDecoration(labelText:"Password Baru"))]),actions:[ElevatedButton(onPressed:()=>Navigator.pop(c,true),child:Text("Ganti Password"))]));
      if(ok2==true){ if(oC.text==_otpCode && nC.text.isNotEmpty){ setState(()=>ADMIN_PASS=nC.text); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text("Password berhasil diganti! Login pake password baru."))); } else { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text("OTP salah!"))); } }
    }
  }

  @override Widget build(BuildContext context){
    return Scaffold(appBar:AppBar(title:Text("AZKAFAR.TV",style:TextStyle(color:Colors.red,fontWeight:FontWeight.bold)),backgroundColor:Colors.black,actions:[if(isAdmin) IconButton(icon:Icon(Icons.logout),onPressed:()=>setState(()=>isAdmin=false))]),
    body:Column(children:[Expanded(child:dramas.isEmpty?Center(child:Text("Belum ada drama.")):ListView.builder(itemCount:dramas.length,itemBuilder:(c,i){ final d=dramas[i]; return GestureDetector(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>WatchPage(drama:d))),child:Container(margin:EdgeInsets.all(10),child:Row(children:[ClipRRect(borderRadius:BorderRadius.circular(10),child:d.poster.startsWith("http")?Image.network(d.poster,width:110,height:160,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(width:110,height:160,color:Colors.grey[800],child:Icon(Icons.movie))):Image.file(File(d.poster),width:110,height:160,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(width:110,height:160,color:Colors.grey[800],child:Icon(Icons.movie)))),SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(d.title,style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),SizedBox(height:6),Text(d.synopsis,maxLines:3,overflow:TextOverflow.ellipsis,style:TextStyle(color:Colors.grey)),SizedBox(height:10),Container(padding:EdgeInsets.symmetric(horizontal:12,vertical:6),decoration:BoxDecoration(color:Colors.red,borderRadius:BorderRadius.circular(20)),child:Text("NONTON SEKARANG")),Text("${d.episodes.length} Episode",style:TextStyle(color:Colors.grey,fontSize:12))]))]))); })),Padding(padding:EdgeInsets.all(12),child:TextButton(onPressed:_login,child:Text(isAdmin?"Masuk Dashboard Admin":"Admin Login",style:TextStyle(color:Colors.grey))))]));
  }
}

class WatchPage extends StatefulWidget { final Drama drama; WatchPage({required this.drama}); @override _WatchPageState createState()=>_WatchPageState(); }
class _WatchPageState extends State<WatchPage> {
  VideoPlayerController? _c; int _idx=0; bool _showAd=false;
  @override void initState(){ super.initState(); _play(0); }
  void _play(int i){ _c?.dispose(); _idx=i; final v=widget.drama.episodes[i].video; _c=v.startsWith("http")?VideoPlayerController.networkUrl(Uri.parse(v)):VideoPlayerController.file(File(v)); _c!.initialize().then((_){ setState(()=>_c!.play()); }); _c!.addListener((){ if(_c!.value.isInitialized && _c!.value.position>=_c!.value.duration && !_showAd){ _onFinish(); } }); }
  void _onFinish(){ if(_idx+1>=widget.drama.episodes.length){ ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text("Drama tamat!"))); return; } setState(()=>_showAd=true); Navigator.push(context,MaterialPageRoute(builder:(_)=>MonetagAdPage(onAdClosed:(){ setState(()=>_showAd=false); _play(_idx+1); }))); }
  @override void dispose(){ _c?.dispose(); super.dispose(); }
  @override Widget build(BuildContext context){ return Scaffold(appBar:AppBar(title:Text("${widget.drama.title} - ${widget.drama.episodes[_idx].title}")),body:Column(children:[AspectRatio(aspectRatio:16/9,child:(_c!=null && _c!.value.isInitialized)?Stack(alignment:Alignment.center,children:[VideoPlayer(_c!),IconButton(icon:Icon(_c!.value.isPlaying?Icons.pause_circle:Icons.play_circle,size:60),onPressed:()=>setState(()=>_c!.value.isPlaying?_c!.pause():_c!.play()))]):Center(child:CircularProgressIndicator())),Padding(padding:EdgeInsets.all(12),child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text("Episode ${_idx+1} / ${widget.drama.episodes.length}"),ElevatedButton(onPressed:(){ if(_idx+1<widget.drama.episodes.length) _onFinish(); },child:Text("Next Episode >>"))])),Padding(padding:EdgeInsets.all(16),child:Text(widget.drama.synopsis))])); }
}

class MonetagAdPage extends StatefulWidget { final VoidCallback onAdClosed; MonetagAdPage({required this.onAdClosed}); @override _MonetagAdPageState createState()=>_MonetagAdPageState(); }
class _MonetagAdPageState extends State<MonetagAdPage> {
  late WebViewController _wc; int _cd=5; bool _can=false;
  @override void initState(){ super.initState(); _wc=WebViewController()..setJavaScriptMode(JavaScriptMode.unrestricted)..loadRequest(Uri.parse(MONETAG_LINK)); Future.doWhile(() async { await Future.delayed(Duration(seconds:1)); if(!mounted) return false; setState( (){ if(_cd>0) _cd--; if(_cd==0) _can=true; }); return _cd>0; }); }
  @override Widget build(BuildContext context){ return Scaffold(appBar:AppBar(title:Text(_can?"Iklan Selesai - Lanjut Nonton":"Tonton Iklan $_cd detik..."),automaticallyImplyLeading:false,actions:[if(_can) TextButton(onPressed:(){ Navigator.pop(context); widget.onAdClosed(); },child:Text("LANJUT >>",style:TextStyle(color:Colors.red,fontWeight:FontWeight.bold)))]),body:WebViewWidget(controller:_wc)); }
}

class AdminPage extends StatefulWidget { final List<Drama> dramas; AdminPage({required this.dramas}); @override _AdminPageState createState()=>_AdminPageState(); }
class _AdminPageState extends State<AdminPage> {
  void _editDrama({Drama? old,int? idx}) async {
    final t=TextEditingController(text:old?.title??""); final s=TextEditingController(text:old?.synopsis??""); final p=TextEditingController(text:old?.poster??"");
    final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(old==null?"Tambah Drama":"Edit Drama"),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:t,decoration:InputDecoration(labelText:"Judul")),TextField(controller:s,decoration:InputDecoration(labelText:"Sinopsis")),TextField(controller:p,decoration:InputDecoration(labelText:"Link Thumbnail / Path File")),SizedBox(height:8),ElevatedButton.icon(icon:Icon(Icons.image),label:Text("Pilih Thumbnail dari Galeri"),onPressed:() async { final x=await ImagePicker().pickImage(source:ImageSource.gallery); if(x!=null) setState(()=>p.text=x.path); }),ElevatedButton.icon(icon:Icon(Icons.add_photo_alternate),label:Text("Pilih Thumbnail dari File"),onPressed:() async { final r=await FilePicker.platform.pickFiles(type:FileType.image); if(r!=null) setState(()=>p.text=r.files.single.path??""); })])),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:Text("Batal")),ElevatedButton(onPressed:()=>Navigator.pop(c,true),child:Text("Simpan"))]));
    if(ok==true){ final d=Drama(title:t.text,synopsis:s.text,poster:p.text,episodes:old?.episodes??[]); setState(()=>idx==null?widget.dramas.add(d):widget.dramas[idx]=d); }
  }
  void _editEpisodes(Drama d) async {
    await showDialog(context:context,builder:(c)=>AlertDialog(title:Text("Episode - ${d.title}"),content:SizedBox(width:double.maxFinite,height:300,child:StatefulBuilder(builder:(ctx,setS)=>ListView.builder(itemCount:d.episodes.length,itemBuilder:(cc,i){ final ep=d.episodes[i]; return ListTile(title:Text(ep.title),subtitle:Text(ep.video,maxLines:1),trailing:IconButton(icon:Icon(Icons.delete,color:Colors.red),onPressed:(){ setS(()=>d.episodes.removeAt(i)); setState((){}); })); }))),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text("Tutup")),ElevatedButton.icon(icon:Icon(Icons.video_file),label:Text("Add Video"),onPressed:() async { final r=await FilePicker.platform.pickFiles(type:FileType.video); if(r!=null){ setState(()=>d.episodes.add(Episode(title:"Episode ${d.episodes.length+1}",video:r.files.single.path??""))); Navigator.pop(c); _editEpisodes(d); } })]));
    setState((){});
  }
  @override Widget build(BuildContext context){ return Scaffold(appBar:AppBar(title:Text("Dashboard Admin"),actions:[IconButton(icon:Icon(Icons.check),onPressed:()=>Navigator.pop(context,true))]),floatingActionButton:FloatingActionButton(onPressed:()=>_editDrama(),child:Icon(Icons.add),backgroundColor:Colors.red),body:ListView.builder(itemCount:widget.dramas.length,itemBuilder:(c,i){ final d=widget.dramas[i]; return ListTile(leading:d.poster.startsWith("http")?Image.network(d.poster,width:50,height:70,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Icon(Icons.movie)):Icon(Icons.movie),title:Text(d.title),subtitle:Text("${d.episodes.length} Episode - ${d.synopsis}",maxLines:1),trailing:Row(mainAxisSize:MainAxisSize.min,children:[IconButton(icon:Icon(Icons.list,color:Colors.blue),onPressed:()=>_editEpisodes(d)),IconButton(icon:Icon(Icons.edit,color:Colors.orange),onPressed:()=>_editDrama(old:d,idx:i)),IconButton(icon:Icon(Icons.delete,color:Colors.red),onPressed:()=>setState(()=>widget.dramas.removeAt(i)))])); })); }
}
