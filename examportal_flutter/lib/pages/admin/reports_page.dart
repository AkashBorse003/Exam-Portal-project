import 'package:flutter/material.dart';
import 'package:file_saver/file_saver.dart';
import '../../models/quiz.dart';
import '../../services/locator.dart';

class ReportsPage extends StatefulWidget {const ReportsPage({super.key});@override State<ReportsPage> createState()=>_ReportsPageState();}
class _ReportsPageState extends State<ReportsPage>{
 List<Quiz> quizzes=[];List<dynamic> ranking=[];int? selected;bool loading=true;bool rankingLoading=false;String? error;
 @override void initState(){super.initState();load();}
 Future<void> load() async {setState(()=>loading=true);try{final data=await quizService.quizzes();if(mounted)setState(()=>quizzes=data);}catch(e){if(mounted)setState(()=>error=e.toString());}finally{if(mounted)setState(()=>loading=false);}}
 Future<void> loadRanking(int? id) async {if(id==null)return;setState((){selected=id;rankingLoading=true;});try{final rows=await reportService.getQuizRanking(id);if(mounted)setState(()=>ranking=rows);}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}finally{if(mounted)setState(()=>rankingLoading=false);}}
 Future<void> export(bool pdf) async {try{final bytes=pdf?await reportService.downloadAdminResultsPdf():await reportService.downloadAdminResultsXlsx();await FileSaver.instance.saveFile(name:pdf?'exam-results':'exam-results',bytes:bytes,ext:pdf?'pdf':'xlsx',mimeType:pdf?MimeType.pdf:MimeType.microsoftExcel);if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Report file prepared.')));}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Report download failed: $e')));}}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Reports & Rankings')),body:loading?const Center(child:CircularProgressIndicator()):error!=null?Center(child:Text(error!)):ListView(padding:const EdgeInsets.all(16),children:[
  Text('Export results',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),
  Wrap(spacing:12,runSpacing:8,children:[FilledButton.icon(onPressed:()=>export(true),icon:const Icon(Icons.picture_as_pdf),label:const Text('Download PDF')),OutlinedButton.icon(onPressed:()=>export(false),icon:const Icon(Icons.table_view),label:const Text('Download XLSX'))]),
  const SizedBox(height:24),Text('Quiz leaderboard',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),
  DropdownButtonFormField<int>(value:selected,decoration:const InputDecoration(labelText:'Select quiz',border:OutlineInputBorder()),items:quizzes.map((q)=>DropdownMenuItem<int>(value:q.qid,child:Text(q.title))).toList(),onChanged:loadRanking),
  const SizedBox(height:12),if(rankingLoading) const Center(child:CircularProgressIndicator()) else if(selected!=null&&ranking.isEmpty) const Text('No ranking data for this quiz.') else ...ranking.map((item){final row=Map<String,dynamic>.from(item as Map);return Card(child:ListTile(leading:CircleAvatar(child:Text('${row['rank']??''}')),title:Text((row['student']??'Student').toString()),subtitle:Text('Percentile: ${(row['percentile'] as num?)?.toStringAsFixed(1)??'0'}'),trailing:Text('${(row['percentage'] as num?)?.toStringAsFixed(1)??'0'}%')));})
 ]));
}
