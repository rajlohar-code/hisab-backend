import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';

class EntryCard extends StatelessWidget {
  final EntryModel entry;
  final VoidCallback? onTap;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onDelete;

  const EntryCard({
    Key? key,
    required this.entry,
    this.onTap,
    this.onApprove,
    this.onReject,
    this.onDelete,
  }) : super(key: key);

  Color _getTypeColor(String type) {
    switch (type) {
      case 'income':
        return const Color(0xFF10B981);
      case 'expense':
        return const Color(0xFFEF4444);
      case 'labour_payout':
      case 'labour_advance':
        return const Color(0xFFF59E0B);
      case 'labour_salary':
        return const Color(0xFF8B5CF6);
      case 'internal_transfer':
        return const Color(0xFF6366F1);
      case 'asset_lend':
      case 'asset_return':
        return const Color(0xFF0EA5E9);
      default:
        return const Color(0xFF64748B);
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'income':
        return Icons.south_west_rounded;
      case 'expense':
        return Icons.north_east_rounded;
      case 'labour_payout':
      case 'labour_advance':
      case 'labour_salary':
        return Icons.badge_outlined;
      case 'internal_transfer':
        return Icons.sync_alt_rounded;
      case 'asset_lend':
      case 'asset_return':
        return Icons.handyman_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  String _formatTypeTitle(String type) {
    switch (type) {
      case 'income':
        return 'INCOME';
      case 'expense':
        return 'EXPENSE';
      case 'labour_payout':
        return 'LABOUR PAYMENT / UPAAD';
      case 'labour_salary':
        return 'LABOUR SALARY';
      case 'labour_advance':
        return 'LABOUR ADVANCE';
      case 'internal_transfer':
        return 'TRANSFER';
      case 'asset_lend':
        return 'ASSET LEND';
      case 'asset_return':
        return 'ASSET RETURN';
      default:
        return type.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final themeColor = _getTypeColor(entry.type);
    final bool isAsset = entry.type == 'asset_lend' || entry.type == 'asset_return';
    final bool isTransfer = entry.type == 'internal_transfer';

    Color statusBg;
    Color statusFg;
    String statusLabel;

    if (entry.status == 'approved') {
      statusBg = const Color(0xFFD1FAE5);
      statusFg = const Color(0xFF065F46);
      statusLabel = 'APPROVED';
    } else if (entry.status == 'rejected') {
      statusBg = const Color(0xFFFEE2E2);
      statusFg = const Color(0xFF991B1B);
      statusLabel = 'REJECTED';
    } else {
      statusBg = const Color(0xFFFEF3C7);
      statusFg = const Color(0xFF92400E);
      statusLabel = 'PENDING';
    }

    String senderName = entry.partyName ?? 'Sender';
    String receiverName = entry.description ?? 'Receiver';

    if (isTransfer && receiverName.toLowerCase().startsWith('transfer:')) {
      final cleaned = receiverName.replaceAll(RegExp(r'Transfer:\s*From\s*', caseSensitive: false), '');
      final parts = cleaned.split(RegExp(r'\s+to\s+', caseSensitive: false));
      if (parts.length == 2) {
        senderName = parts[0].trim();
        receiverName = parts[1].replaceAll('.', '').trim();
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF64748B).withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Overflow-safe Meta Bar
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: themeColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(_getTypeIcon(entry.type), size: 12, color: themeColor),
                                const SizedBox(width: 4),
                                Text(
                                  _formatTypeTitle(entry.type),
                                  style: TextStyle(
                                    color: themeColor,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              statusLabel,
                              style: TextStyle(
                                color: statusFg,
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      entry.date,
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w500),
                    ),
                    if (onDelete != null) ...[
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: onDelete,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFEF4444)),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),

                if (isAsset) ...[
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.handyman_rounded, color: Color(0xFF0EA5E9), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.assetName ?? 'Machine Asset',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(Icons.person_outline, size: 13, color: Colors.grey.shade600),
                                const SizedBox(width: 3),
                                Text(
                                  entry.partyName ?? 'General',
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                                ),
                                if (entry.siteName != null && entry.siteName!.isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  Icon(Icons.location_on_outlined, size: 13, color: Colors.grey.shade600),
                                  const SizedBox(width: 2),
                                  Expanded(
                                    child: Text(
                                      entry.siteName!,
                                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ] else if (isTransfer) ...[
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.swap_horiz_rounded, color: Color(0xFF6366F1), size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    senderName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 4.0),
                                  child: Icon(Icons.arrow_forward_rounded, size: 12, color: Color(0xFF6366F1)),
                                ),
                                Flexible(
                                  child: Text(
                                    receiverName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              entry.siteName != null && entry.siteName!.isNotEmpty
                                  ? 'Transfer • Site: ${entry.siteName!}'
                                  : 'Internal Partner / Manager Transfer',
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        currencyFormat.format(entry.amount),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF6366F1),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: themeColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(_getTypeIcon(entry.type), color: themeColor, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.partyName ?? 'General Transaction',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                if (entry.siteName != null && entry.siteName!.isNotEmpty) ...[
                                  Icon(Icons.location_on_outlined, size: 12, color: Colors.grey.shade600),
                                  const SizedBox(width: 2),
                                  Text(
                                    entry.siteName!,
                                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                if (entry.description != null && entry.description!.isNotEmpty)
                                  Expanded(
                                    child: Text(
                                      entry.description!,
                                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${entry.type == "income" ? "+" : (entry.type == "expense" ? "-" : "")} ${currencyFormat.format(entry.amount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: themeColor,
                        ),
                      ),
                    ],
                  ),
                ],

                if (entry.status == 'pending' && onApprove != null && onReject != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onReject,
                          icon: const Icon(Icons.close_rounded, color: Color(0xFFEF4444), size: 14),
                          label: const Text('Reject', style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold, fontSize: 11)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFFECACA)),
                            backgroundColor: const Color(0xFFFEF2F2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(vertical: 6),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: onApprove,
                          icon: const Icon(Icons.check_rounded, size: 14),
                          label: const Text('Approve', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(vertical: 6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }
}
