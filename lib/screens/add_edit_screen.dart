import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/record.dart';
import '../services/firestore_service.dart';
import '../services/log_service.dart';

class AddEditScreen extends StatefulWidget {
  final Record? record;
  const AddEditScreen({Key? key, this.record}) : super(key: key);

  @override
  _AddEditScreenState createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late Record _record;
  final FirestoreService _firestore = FirestoreService();
  bool _saving = false;

  final _titleCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _definitionCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();
  final _etymologyCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _language = 'TR';

  @override
  void initState() {
    super.initState();
    if (widget.record != null) {
      _record = widget.record!;
      _titleCtrl.text = _record.title;
      _categoryCtrl.text = _record.category;
      _definitionCtrl.text = _record.content.definition;
      _tagsCtrl.text = _record.aiMetadata.autoTags.join(', ');
      _etymologyCtrl.text = _record.content.etymology;
      _notesCtrl.text = _record.content.notes;
      _language = _record.language;
    } else {
      _record = Record();
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _categoryCtrl.dispose();
    _definitionCtrl.dispose();
    _tagsCtrl.dispose();
    _etymologyCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.record == null ? 'Yeni Kayıt' : 'Düzenle')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(controller: _titleCtrl, decoration: InputDecoration(labelText: 'Başlık'), validator: (v) => v!.isEmpty ? 'Zorunlu' : null),
              SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _language,
                items: ['TR', 'KZ', 'UZ', 'TM', 'AZ', 'KY'].map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
                onChanged: (v) => setState(() => _language = v ?? 'TR'),
                decoration: InputDecoration(labelText: 'Dil'),
              ),
              SizedBox(height: 12),
              TextFormField(controller: _categoryCtrl, decoration: InputDecoration(labelText: 'Kategori')),
              SizedBox(height: 12),
              TextFormField(controller: _definitionCtrl, decoration: InputDecoration(labelText: 'Tanım'), maxLines: 3),
              SizedBox(height: 12),
              TextFormField(controller: _etymologyCtrl, decoration: InputDecoration(labelText: 'Etimoloji')),
              SizedBox(height: 12),
              TextFormField(controller: _notesCtrl, decoration: InputDecoration(labelText: 'Notlar'), maxLines: 2),
              SizedBox(height: 12),
              TextFormField(controller: _tagsCtrl, decoration: InputDecoration(labelText: 'Etiketler (virgülle ayırın)')),
              SizedBox(height: 24),
              _saving
                  ? CircularProgressIndicator()
                  : ElevatedButton.icon(
                onPressed: _save,
                icon: Icon(Icons.save),
                label: Text('Kaydet'),
                style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 45)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final logService = Provider.of<LogService>(context, listen: false);

    _record.language = _language;
    _record.title = _titleCtrl.text.trim();
    _record.category = _categoryCtrl.text.trim();
    _record.content.definition = _definitionCtrl.text.trim();
    _record.content.etymology = _etymologyCtrl.text.trim();
    _record.content.notes = _notesCtrl.text.trim();
    _record.aiMetadata.autoTags = _tagsCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    try {
      if (widget.record == null) {
        await _firestore.addRecord(_record, logService: logService);
        logService.info('Yeni kayıt kaydedildi', details: _record.title);
      } else {
        await _firestore.updateRecord(_record, logService: logService);
        logService.info('Kayıt güncellendi', details: _record.title);
      }
      Navigator.pop(context);
    } catch (e, stack) {
      logService.error('Kayıt işlemi başarısız', details: _record.title, error: e, stackTrace: stack);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Kayıt hatası: $e')));
    } finally {
      setState(() => _saving = false);
    }
  }
}