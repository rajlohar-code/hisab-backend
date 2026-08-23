import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/entry_card.dart';

class PendingScreen extends StatelessWidget {
  const PendingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Telegram Entries'),
        backgroundColor: Colors.orange.shade800,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          final pendingList = provider.pendingEntries;

          if (pendingList.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, size: 64, color: Colors.green),
                  SizedBox(height: 12),
                  Text('All pending entries reviewed!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text('New Telegram messages will appear here.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: pendingList.length,
            padding: const EdgeInsets.only(top: 8, bottom: 20),
            itemBuilder: (context, index) {
              final entry = pendingList[index];
              return EntryCard(
                entry: entry,
                onApprove: () async {
                  bool success = await provider.approveEntry(entry.id);
                  if (success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Entry approved!'), backgroundColor: Colors.green),
                    );
                  }
                },
                onReject: () async {
                  bool success = await provider.rejectEntry(entry.id);
                  if (success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Entry rejected.'), backgroundColor: Colors.red),
                    );
                  }
                },
                onDelete: () async {
                  bool ok = await provider.deleteEntry(entry.id);
                  if (ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Pending entry deleted.'), backgroundColor: Colors.red),
                    );
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
