import 'package:flutter/material.dart';
import '../../services/locator.dart';
class NotificationsPage extends StatefulWidget { const NotificationsPage({super.key}); @override State<NotificationsPage> createState()=>_NotificationsPageState(); }
class _NotificationsPageState extends State<NotificationsPage> {
 List<Map<String,dynamic>> rows=[]; bool loading=true; String? error;
 @override void initState(){super.initState();load();}
 Future<void> load() async {setState(()=>loading=true);try{final v=await notificationService.getMine();if(mounted)setState(()=>rows=v);}catch(e){if(mounted)setState(()=>error=e.toString());}finally{if(mounted)setState(()=>loading=false);}}
 Future<void> markAll() async {try{await notificationService.markAllRead();await load();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}}
 Future<void> mark(Map<String,dynamic> row) async {final id=(row['id'] as num?)?.toInt();if(id==null||row['read']==true)return;try{await notificationService.markRead(id);await load();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Notifications'),actions:[TextButton(onPressed:rows.any((e)=>e['read']!=true)?markAll:null,child:const Text('Mark all read'))]),body:loading?const Center(child:CircularProgressIndicator()):error!=null?Center(child:Text(error!)):rows.isEmpty?const Center(child:Text('No notifications.')):RefreshIndicator(onRefresh:load,child:ListView.builder(itemCount:rows.length,itemBuilder:(context,i){final row=rows[i];final read=row['read']==true;return Card(child:ListTile(leading:Icon(read?Icons.notifications_none:Icons.notifications_active),title:Text((row['message']??'').toString(),style:TextStyle(fontWeight:read?FontWeight.normal:FontWeight.bold)),subtitle:Text('${row['type']??'INFO'} • ${row['createdAt']??''}'),onTap:()=>mark(row)));})));
}