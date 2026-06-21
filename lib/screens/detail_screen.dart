import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import '../models/record.dart';
import '../services/firestore_service.dart';
import '../services/log_service.dart';
import 'add_edit_screen.dart';

class DetailScreen extends StatefulWidget {
  final Record record;
  const DetailScreen({Key? key, required this.record}) : super(key: key);

  @override
  _DetailScreenState createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final FirestoreService _firestore = FirestoreService();
  late Record _record;

  @override
  void initState() {
    super.initState();
    _record = widget.record;
  }

  @override
  Widget build(BuildContext context) {
    final jsonString = const JsonEncoder.withIndent('  ').convert(_record.toFirestore());

    return Scaffold(
      appBar: AppBar(
        title: Text(_record.title),
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () async {
              final logService = Provider.of<LogService>(context, listen: false);
              await Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditScreen(record: _record)));
              final updated = await _firestore.getRecordById(_record.sync.firebaseId, logService: logService);
              if (updated != null) {
                setState(() => _record = updated);
                logService.info('Kayıt yeniden yüklendi', details: _record.title);
              }
            },
          ),
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: _deleteRecord,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_record.title, style: Theme.of(context).textTheme.headlineSmall),
                    SizedBox(height: 8),
                    Row(children: [Chip(label: Text(_record.language)), SizedBox(width: 8), Chip(label: Text(_record.category))]),
                    if (_record.aiMetadata.autoTags.isNotEmpty) ...[
                      SizedBox(height: 8),
                      Wrap(spacing: 4, children: _record.aiMetadata.autoTags.map((tag) => Chip(label: Text(tag, style: TextStyle(fontSize: 12)), backgroundColor: Theme.of(context).colorScheme.secondaryContainer)).toList()),
                    ],
                    SizedBox(height: 8),
                    Text('Senkronizasyon: ${_record.sync.status}', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tanım', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text(_record.content.definition.isNotEmpty ? _record.content.definition : 'Tanım bulunmuyor'),
                    if (_record.content.etymology.isNotEmpty) ...[ SizedBox(height: 12), Text('Etimoloji', style: TextStyle(fontWeight: FontWeight.bold)), Text(_record.content.etymology) ],
                    if (_record.content.notes.isNotEmpty) ...[ SizedBox(height: 12), Text('Notlar', style: TextStyle(fontWeight: FontWeight.bold)), Text(_record.content.notes) ],
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            if (_record.linguisticFeatures.vowelDrop || _record.linguisticFeatures.consonantSoftening || _record.linguisticFeatures.vowelHarmony || _record.linguisticFeatures.root.isNotEmpty || _record.linguisticFeatures.suffixes.isNotEmpty)
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dil Bilgisi Özellikleri', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      if (_record.linguisticFeatures.vowelDrop) Text('Ünlü Düşmesi: Var'),
                      if (_record.linguisticFeatures.consonantSoftening) Text('Ünsüz Yumuşaması: Var'),
                      if (_record.linguisticFeatures.vowelHarmony) Text('Büyük Ünlü Uyumu: Var'),
                      if (_record.linguisticFeatures.root.isNotEmpty) Text('Kök: ${_record.linguisticFeatures.root}'),
                      if (_record.linguisticFeatures.suffixes.isNotEmpty) Text('Ekler: ${_record.linguisticFeatures.suffixes.join(', ')}'),
                    ],
                  ),
                ),
              ),
            SizedBox(height: 16),
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('JSON Verisi', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark ? Colors.grey[850] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SelectableText(jsonString, style: TextStyle(fontFamily: 'monospace', fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteRecord() async {
    final logService = Provider.of<LogService>(context, listen: false);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Sil'),
        content: Text('Bu kaydı silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('Sil', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await _firestore.deleteRecord(_record.sync.firebaseId, logService: logService);
        logService.warning('Kayıt silindi', details: _record.title);
        Navigator.pop(context);
      } catch (e, stack) {
        logService.error('Silme hatası', details: _record.title, error: e, stackTrace: stack);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Silme hatası: $e')));
      }
    }
  }
}