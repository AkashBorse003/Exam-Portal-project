import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:file_saver/file_saver.dart';
import '../../models/quiz_result.dart';
import '../../services/locator.dart';
class StudentHistoryPage extends StatefulWidget { const StudentHistoryPage({super.key}); @override State<StudentHistoryPage> createState()=>_StudentHistoryPageState(); }
class _StudentHistoryPageState extends State<StudentHistoryPage>{
 List<QuizResult> rows=[];bool loading=true;String? error;
 @override void initState(){super.initState();load();}
 Future<void> load() async {setState(()=>loading=true);try{final data=await resultService.getMyResults();final list=(data as List).map((e)=>QuizResult.fromJson(Map<String,dynamic>.from(e as Map))).toList();if(mounted)setState(()=>rows=list);}catch(e){if(mounted)setState(()=>error=e.toString());}finally{if(mounted)setState(()=>loading=false);}}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Exam History')),body:loading?const Center(child:CircularProgressIndicator()):error!=null?Center(child:Text(error!)):rows.isEmpty?const Center(child:Text('No exam attempts yet.')):RefreshIndicator(onRefresh:load,child:ListView.builder(itemCount:rows.length,itemBuilder:(context,i){final r=rows[i];return Card(child:ListTile(leading:CircleAvatar(child:Text('${r.percentage.toStringAsFixed(0)}%')),title:Text(r.quizTitle),subtitle:Text('Marks: ${r.marks} / ${r.maxMarks}'),trailing:Row(mainAxisSize:MainAxisSize.min,children:[Icon(r.pendingGrading?Icons.pending_actions:(r.passed?Icons.check_circle:Icons.info_outline),color:r.pendingGrading?Colors.orange:(r.passed?Colors.green:Colors.orange)),if(r.passed)IconButton(tooltip:'Download certificate',onPressed:()=>downloadCertificate(r),icon:const Icon(Icons.workspace_premium))]),onTap:()=>context.push('/result',extra:r)));})));
}