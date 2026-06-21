import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../models/record.dart';
import 'add_edit_screen.dart';
import 'detail_screen.dart';
import 'settings_screen.dart';
import 'log_viewer_screen.dart';
import 'login_screen.dart';
import 'camera_screen.dart';
import 'about_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestore = FirestoreService();
  final TextEditingController _searchController = TextEditingController();
  String _languageFilter = '';
  String _categoryFilter = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kayıtlar'),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
            tooltip: 'Filtrele',
          ),
          IconButton(
            icon: Icon(Icons.camera_alt),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CameraScreen())),
            tooltip: 'Kamera & OCR',
          ),
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen())),
            tooltip: 'Ayarlar',
          ),
          IconButton(
            icon: Icon(Icons.bug_report),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LogViewerScreen())),
            tooltip: 'Uygulama Logları',
          ),
          IconButton(
            icon: Icon(Icons.info),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AboutScreen())),
            tooltip: 'Hakkında',
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await AuthService().signOut();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
            },
            tooltip: 'Çıkış',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: StreamBuilder<List<Record>>(
              stream: _firestore.getRecords(language: _languageFilter.isEmpty ? null : _languageFilter),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting)
                  return Center(child: CircularProgressIndicator());
                if (snapshot.hasError)
                  return Center(child: Text('Veriler yüklenemedi: ${snapshot.error}', textAlign: TextAlign.center));
                if (!snapshot.hasData || snapshot.data!.isEmpty)
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inbox, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('Henüz kayıt bulunmuyor.'),
                      ],
                    ),
                  );

                var records = snapshot.data!;
                if (_searchController.text.isNotEmpty) {
                  final q = _searchController.text.toLowerCase();
                  records = records.where((r) {
                    return r.title.toLowerCase().contains(q) ||
                        r.content.definition.toLowerCase().contains(q) ||
                        r.category.toLowerCase().contains(q);
                  }).toList();
                }
                if (_categoryFilter.isNotEmpty)
                  records = records.where((r) => r.category == _categoryFilter).toList();

                return ListView.builder(
                  padding: EdgeInsets.all(8),
                  itemCount: records.length,
                  itemBuilder: (context, index) => _buildRecordCard(records[index]),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditScreen())),
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Başlık veya içerik ara...',
          prefixIcon: Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(icon: Icon(Icons.clear), onPressed: () { _searchController.clear(); setState(() {}); })
              : null,
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _buildRecordCard(Record record) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: Colors.blueGrey,
          child: Text(record.language, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        title: Text(record.title, style: TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(record.category),
        trailing: Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(record: record))),
      ),
    );
  }

  void _showFilterDialog() {
    String tempLang = _languageFilter;
    String tempCat = _categoryFilter;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Filtrele'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: tempLang,
                items: ['', 'TR', 'KZ', 'UZ', 'TM', 'AZ', 'KY']
                    .map((l) => DropdownMenuItem(value: l, child: Text(l.isEmpty ? 'Tüm Diller' : l)))
                    .toList(),
                onChanged: (v) => setDialogState(() => tempLang = v ?? ''),
                decoration: InputDecoration(labelText: 'Dil'),
              ),
              SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(labelText: 'Kategori'),
                controller: TextEditingController(text: tempCat),
                onChanged: (v) => tempCat = v,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('İptal')),
            ElevatedButton(onPressed: () {
              setState(() { _languageFilter = tempLang; _categoryFilter = tempCat; });
              Navigator.pop(context);
            }, child: Text('Uygula')),
          ],
        ),
      ),
    );
  }
}