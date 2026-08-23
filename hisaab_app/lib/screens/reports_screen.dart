import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/summary_card.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial Reports & Summary'),
        backgroundColor: Colors.indigo.shade800,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          final summary = provider.summary;
          final double income = (summary['total_income'] ?? 0.0).toDouble();
          final double expense = (summary['total_expense'] ?? 0.0).toDouble();
          final double balance = (summary['net_balance'] ?? 0.0).toDouble();
          final int count = (summary['approved_entries_count'] ?? 0) as int;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SummaryCard(
                  title: 'Net Profit / Balance',
                  amount: balance,
                  icon: Icons.account_balance_wallet,
                  color: Colors.indigo,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SummaryCard(
                        title: 'Total Income',
                        amount: income,
                        icon: Icons.arrow_downward,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SummaryCard(
                        title: 'Total Expense',
                        amount: expense,
                        icon: Icons.arrow_upward,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('System Metrics', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.receipt_long, color: Colors.blue),
                          title: const Text('Total Approved Entries'),
                          trailing: Text('$count', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                        ListTile(
                          leading: const Icon(Icons.pending_actions, color: Colors.orange),
                          title: const Text('Pending Telegram Entries'),
                          trailing: Text('${provider.pendingCount}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
