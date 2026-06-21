import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/log_service.dart';

class LogViewerScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final logService = Provider.of<LogService>(context);
    final logs = logService.logs;

    return Scaffold(
      appBar: AppBar(
        title: Text('Uygulama Logları'),
        actions: [
          if (logs.isNotEmpty)
            IconButton(
              icon: Icon(Icons.delete_sweep),
              onPressed: () {
                logService.clearLogs();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Loglar temizlendi')));
              },
            ),
        ],
      ),
      body: logs.isEmpty
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.assignment, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Henüz log bulunmuyor.', style: TextStyle(color: Colors.grey)),
          ],
        ),
      )
          : ListView.builder(
        itemCount: logs.length,
        itemBuilder: (context, index) {
          final log = logs[index];
          Color levelColor;
          switch (log.level) {
            case 'ERROR':
              levelColor = Colors.red;
              break;
            case 'WARNING':
              levelColor = Colors.orange;
              break;
            default:
              levelColor = Theme.of(context).textTheme.bodyMedium!.color!;
          }
          return Card(
            margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: levelColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          log.level,
                          style: TextStyle(fontWeight: FontWeight.bold, color: levelColor),
                        ),
                      ),
                      Spacer(),
                      Text(
                        '${log.timestamp.hour}:${log.timestamp.minute}:${log.timestamp.second}',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Text(log.message),
                  if (log.details != null) ...[
                    SizedBox(height: 4),
                    Text(
                      log.details!,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}