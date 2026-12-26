import 'package:flutter/material.dart';
void main() => runApp(MaterialApp(debugShowCheckedModeBanner: false, home: Home()));

class Home extends StatefulWidget {
  @override
  State<Home> createState() => _HomeState();
}
class _HomeState extends State<Home> {
  int idx = 0;
  List<Map> dramas = [
    {"t":"Queen of Tears","g":"Romance","e":"16 Eps"},
    {"t":"Vincenzo","g":"Action","e":"20 Eps"},
    {"t":"Business Proposal","g":"Comedy","e":"12 Eps"},
    {"t":"Squid Game","g":"Thriller","e":"9 Eps"},
    {"t":"Crash Landing","g":"Romance","e":"16 Eps"},
    {"t":"All of Us Are Dead","g":"Horror","e":"12 Eps"},
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0A0A),
      appBar: AppBar(backgroundColor: Colors.black, title: Row(children:[Icon(Icons.play_circle_fill,color:Colors.red,size:28), SizedBox(width:6), Text("AZKA",style:TextStyle(fontWeight:FontWeight.bold)), Text("FARTV",style:TextStyle(fontWeight:FontWeight.bold,color:Colors.red))])),
      body: Column(children:[
        Container(height:170, margin: EdgeInsets.all(12), decoration: BoxDecoration(color:Colors.red,borderRadius:BorderRadius.circular(16)), child: Stack(children:[
          Positioned(bottom:12,left:12,right:12,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text("🔥 TRENDING HARI INI",style:TextStyle(color:Colors.yellow,fontWeight:FontWeight.bold)),
            Text("Queen of Tears",style:TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:Colors.white)),
            SizedBox(height:6),
            ElevatedButton.icon(onPressed:(){},icon:Icon(Icons.play_arrow),label:Text("NONTON SEKARANG"),style:ElevatedButton.styleFrom(backgroundColor:Colors.white,foregroundColor:Colors.red)),
          ]))
        ])),
        Expanded(child: GridView.builder(padding:EdgeInsets.all(10), gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,childAspectRatio:0.75,crossAxisSpacing:10,mainAxisSpacing:10), itemCount:dramas.length, itemBuilder:(c,i){
          var d=dramas[i];
          return GestureDetector(onTap:(){ Navigator.push(context,MaterialPageRoute(builder:(_)=>Detail(t:d["t"],g:d["g"],e:d["e"]))); }, child: Container(decoration:BoxDecoration(color:Color(0xFF1E1E1E),borderRadius:BorderRadius.circular(12)), child: Column(children:[
            Expanded(child: Container(decoration:BoxDecoration(color:Colors.grey[800],borderRadius:BorderRadius.vertical(top:Radius.circular(12))), child: Center(child: Icon(Icons.movie,size:50,color:Colors.red)))),
            Padding(padding:EdgeInsets.all(8), child: Column(crossAxisAlignment:CrossAxisAlignment.start, children:[Text(d["t"],maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontWeight:FontWeight.bold,color:Colors.white)), Text("${d["g"]} • ${d["e"]}",style:TextStyle(color:Colors.grey,fontSize:12))]))
          ])));
        }))
      ]),
      bottomNavigationBar: BottomNavigationBar(currentIndex:idx,onTap:(i)=>setState(()=>idx=i),backgroundColor:Colors.black,selectedItemColor:Colors.red,unselectedItemColor:Colors.grey,items:[BottomNavigationBarItem(icon:Icon(Icons.home),label:"Home"),BottomNavigationBarItem(icon:Icon(Icons.favorite),label:"Favorit"),BottomNavigationBarItem(icon:Icon(Icons.person),label:"Profil")]),
    );
  }
}
class Detail extends StatelessWidget {
  final String t,g,e; Detail({required this.t,required this.g,required this.e});
  @override
  Widget build(BuildContext context){
    return Scaffold(appBar:AppBar(title:Text(t),backgroundColor:Colors.black), backgroundColor:Color(0xFF0A0A0A), body: Padding(padding:EdgeInsets.all(16), child: Column(crossAxisAlignment:CrossAxisAlignment.start, children:[
      Container(height:200, decoration:BoxDecoration(color:Colors.grey[900],borderRadius:BorderRadius.circular(16)), child: Center(child: Icon(Icons.play_circle_fill,size:80,color:Colors.red))),
      SizedBox(height:16),
      Text(t,style:TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:Colors.white)),
      Text("$g • $e • HD • Sub Indo",style:TextStyle(color:Colors.grey)),
      SizedBox(height:12),
      Text("Sinopsis drama $t. Nonton gratis di Azkafartv, lengkap subtitle Indonesia, kualitas HD.",style:TextStyle(color:Colors.white70)),
      SizedBox(height:20),
      SizedBox(width:double.infinity, child: ElevatedButton.icon(onPressed:(){ ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text("Memutar $t Episode 1"))); }, icon:Icon(Icons.play_arrow), label:Text("TONTON EPISODE 1"), style:ElevatedButton.styleFrom(backgroundColor:Colors.red,padding:EdgeInsets.all(14)))),
      SizedBox(height:10),
      SizedBox(width:double.infinity, child: OutlinedButton.icon(onPressed:(){ ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text("Ditambah ke Favorit!"))); }, icon:Icon(Icons.favorite_border), label:Text("Tambah Favorit"))),
    ])));
  }
}