import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyNotesApp());
}
class MyNotesApp extends StatelessWidget {
  const MyNotesApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'ملاحظاتي', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3:true,colorSchemeSeed:Colors.deepPurple),
    home: const Gate());
}
class Gate extends StatelessWidget {
  const Gate({super.key});
  @override Widget build(BuildContext context) => StreamBuilder<User?>(
    stream:FirebaseAuth.instance.authStateChanges(),
    builder:(c,s)=>s.data==null?const LoginPage():const NotesPage());
}
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override State<LoginPage> createState()=>_LoginPageState();
}
class _LoginPageState extends State<LoginPage>{
  final email=TextEditingController(), pass=TextEditingController();
  bool register=false,busy=false; String error='';
  Future<void> submit() async {setState(()=>busy=true);try{
    if(register){await FirebaseAuth.instance.createUserWithEmailAndPassword(email:email.text.trim(),password:pass.text);}
    else{await FirebaseAuth.instance.signInWithEmailAndPassword(email:email.text.trim(),password:pass.text);}
  }catch(e){setState(()=>error=e.toString());}finally{if(mounted)setState(()=>busy=false);}}
  Future<void> google() async {try{
    final a=await GoogleSignIn().signIn(); if(a==null)return;
    final t=await a.authentication;
    await FirebaseAuth.instance.signInWithCredential(GoogleAuthProvider.credential(accessToken:t.accessToken,idToken:t.idToken));
  }catch(e){setState(()=>error=e.toString());}}
  @override Widget build(BuildContext c)=>Scaffold(body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
    const Icon(Icons.note_alt,size:70),const Text('ملاحظاتي',style:TextStyle(fontSize:30)),
    TextField(controller:email,decoration:const InputDecoration(labelText:'البريد الإلكتروني')),
    TextField(controller:pass,obscureText:true,decoration:const InputDecoration(labelText:'كلمة المرور')),
    if(error.isNotEmpty) Text(error,style:const TextStyle(color:Colors.red)),
    FilledButton(onPressed:busy?null:submit,child:Text(register?'إنشاء حساب':'تسجيل الدخول')),
    TextButton(onPressed:()=>setState(()=>register=!register),child:Text(register?'لدي حساب':'إنشاء حساب جديد')),
    OutlinedButton.icon(onPressed:google,icon:const Icon(Icons.login),label:const Text('الدخول باستخدام Google'))
  ]))));
}
class NotesPage extends StatefulWidget{const NotesPage({super.key});@override State<NotesPage> createState()=>_NotesPageState();}
class _NotesPageState extends State<NotesPage>{
  final search=TextEditingController();
  CollectionReference<Map<String,dynamic>> get notes=>FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser!.uid).collection('notes');
  Future<void> addNote([DocumentSnapshot<Map<String,dynamic>>? old])async{
    final title=TextEditingController(text:old?.data()?['title']??'');
    final body=TextEditingController(text:old?.data()?['body']??'');
    await showDialog(context:context,builder:(ctx)=>AlertDialog(title:Text(old==null?'ملاحظة جديدة':'تعديل الملاحظة'),content:Column(mainAxisSize:MainAxisSize.min,children:[
      TextField(controller:title,decoration:const InputDecoration(labelText:'العنوان')),
      TextField(controller:body,minLines:3,maxLines:5,decoration:const InputDecoration(labelText:'التفاصيل'))
    ]),actions:[
      TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('إلغاء')),
      FilledButton(onPressed:()async{if(title.text.trim().isEmpty)return;final data={'title':title.text.trim(),'body':body.text.trim(),'updatedAt':FieldValue.serverTimestamp(),'createdAt':old?.data()?['createdAt']??FieldValue.serverTimestamp()};if(old==null){await notes.add(data);}else{await notes.doc(old.id).update(data);}if(ctx.mounted)Navigator.pop(ctx);},child:const Text('حفظ'))
    ]));
    title.dispose();body.dispose();
  }
  @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('ملاحظاتي'),actions:[IconButton(onPressed:()=>FirebaseAuth.instance.signOut(),icon:const Icon(Icons.logout))]),
    floatingActionButton:FloatingActionButton.extended(onPressed:()=>addNote(),icon:const Icon(Icons.add),label:const Text('ملاحظة')),
    body:Column(children:[Padding(padding:const EdgeInsets.all(12),child:TextField(controller:search,onChanged:(_)=>setState((){}),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'ابحث في ملاحظاتك',border:OutlineInputBorder()))),
      Expanded(child:StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:notes.orderBy('updatedAt',descending:true).snapshots(),builder:(c,s){if(s.hasError)return Center(child:Text('خطأ: ${s.error}'));if(!s.hasData)return const Center(child:CircularProgressIndicator());final q=search.text.toLowerCase();final docs=s.data!.docs.where((d)=>('${d.data()['title']} ${d.data()['body']}').toLowerCase().contains(q)).toList();return ListView(children:docs.map((d)=>ListTile(title:Text(d.data()['title']??''),subtitle:Text(d.data()['body']??''),onTap:()=>addNote(d),trailing:IconButton(icon:const Icon(Icons.delete),onPressed:()=>notes.doc(d.id).delete()))).toList());}))
    ]));
}
