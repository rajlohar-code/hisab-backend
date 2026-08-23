import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/entry.dart';
import '../providers/app_provider.dart';
import '../widgets/entry_card.dart';
import 'edit_entry_screen.dart';

class EntriesScreen extends StatefulWidget {
  const EntriesScreen({Key? key}) : super(key: key);

  @override
  State<EntriesScreen> createState() => _EntriesScreenState();
}

class _EntriesScreenState extends State<EntriesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _selectedStatusFilter = 'ALL';
  String _selectedTypeFilter = 'ALL';
  String _selectedDateFilter = 'ALL';
  DateTimeRange? _customDateRange;

  final List<String> _statuses = ['ALL', 'PENDING', 'APPROVED', 'REJECTED'];

  final Map<String, String> _typeLabels = {
    'ALL': 'All Categories',
    'income': 'Income 📥',
    'expense': 'Expense 📤',
    'labour_salary': 'Labour Salary 👷',
    'labour_advance': 'Labour Advance 💵',
    'internal_transfer': 'Transfer 💸',
    'asset_lend': 'Asset Lend 🛠️',
    'asset_return': 'Asset Return 🔁',
  };

  final Map<String, String> _dateLabels = {
    'ALL': 'All Time 📅',
    'TODAY': 'Today ☀️',
    'THIS_WEEK': 'This Week 📆',
    'THIS_MONTH': 'This Month 🗓️',
    'CUSTOM': 'Custom Range 🔍',
  };

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _isDateInRange(String entryDateStr, String filterKey) {
    try {
      final entryDate = DateFormat('yyyy-MM-dd').parse(entryDateStr);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      if (filterKey == 'TODAY') {
        return entryDate.year == today.year && entryDate.month == today.month && entryDate.day == today.day;
      } else if (filterKey == 'THIS_WEEK') {
        final firstDayOfWeek = today.subtract(Duration(days: today.weekday - 1));
        return entryDate.isAfter(firstDayOfWeek.subtract(const Duration(days: 1))) &&
            entryDate.isBefore(today.add(const Duration(days: 1)));
      } else if (filterKey == 'THIS_MONTH') {
        return entryDate.year == today.year && entryDate.month == today.month;
      } else if (filterKey == 'CUSTOM' && _customDateRange != null) {
        return entryDate.isAfter(_customDateRange!.start.subtract(const Duration(days: 1))) &&
            entryDate.isBefore(_customDateRange!.end.add(const Duration(days: 1)));
      }
    } catch (_) {}
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'All Business Entries',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0.5,
        centerTitle: false,
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          final allEntries = provider.entries;

          final pendingCount = allEntries.where((e) => e.status.toLowerCase() == 'pending').length;
          final approvedCount = allEntries.where((e) => e.status.toLowerCase() == 'approved').length;
          final rejectedCount = allEntries.where((e) => e.status.toLowerCase() == 'rejected').length;

          List<EntryModel> list = List.from(allEntries);

          if (_selectedStatusFilter != 'ALL') {
            list = list.where((e) => e.status.toLowerCase() == _selectedStatusFilter.toLowerCase()).toList();
          }

          if (_selectedTypeFilter != 'ALL') {
            list = list.where((e) => e.type == _selectedTypeFilter).toList();
          }

          if (_selectedDateFilter != 'ALL') {
            list = list.where((e) => _isDateInRange(e.date, _selectedDateFilter)).toList();
          }

          if (_searchQuery.isNotEmpty) {
            final q = _searchQuery.toLowerCase();
            list = list.where((e) {
              final party = e.partyName?.toLowerCase() ?? '';
              final desc = e.description?.toLowerCase() ?? '';
              final site = e.siteName?.toLowerCase() ?? '';
              final asset = e.assetName?.toLowerCase() ?? '';
              return party.contains(q) || desc.contains(q) || site.contains(q) || asset.contains(q);
            }).toList();
          }

          double totalAmount = 0.0;
          for (var e in list) {
            totalAmount += e.amount;
          }

          return Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
                        decoration: InputDecoration(
                          hintText: 'Search party, site, description...',
                          hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                          prefixIcon: Icon(Icons.search_rounded, size: 20, color: Colors.grey.shade600),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                        ),
                        onChanged: (val) => setState(() => _searchQuery = val),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.all(3),
                      child: Row(
                        children: _statuses.map((st) {
                          final isSelected = _selectedStatusFilter == st;
                          int count = allEntries.length;
                          if (st == 'PENDING') count = pendingCount;
                          if (st == 'APPROVED') count = approvedCount;
                          if (st == 'REJECTED') count = rejectedCount;

                          Color activeBg = Colors.white;
                          Color activeText = const Color(0xFF0F172A);

                          if (st == 'APPROVED') activeText = const Color(0xFF059669);
                          if (st == 'PENDING') activeText = const Color(0xFFD97706);
                          if (st == 'REJECTED') activeText = const Color(0xFFDC2626);

                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedStatusFilter = st),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                decoration: BoxDecoration(
                                  color: isSelected ? activeBg : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.05),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          )
                                        ]
                                      : [],
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '$st ($count)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    color: isSelected ? activeText : Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 10),

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ..._dateLabels.keys.map((dKey) {
                            final isSelected = _selectedDateFilter == dKey;
                            String label = _dateLabels[dKey]!;
                            if (dKey == 'CUSTOM' && _customDateRange != null) {
                              label = '${DateFormat('MMM d').format(_customDateRange!.start)} - ${DateFormat('MMM d').format(_customDateRange!.end)}';
                            }
                            return Padding(
                              padding: const EdgeInsets.only(right: 6.0),
                              child: ChoiceChip(
                                label: Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                    color: isSelected ? const Color(0xFF4F46E5) : Colors.grey.shade700,
                                  ),
                                ),
                                selected: isSelected,
                                selectedColor: const Color(0xFFEEF2FF),
                                backgroundColor: Colors.white,
                                side: BorderSide(
                                  color: isSelected ? const Color(0xFF818CF8) : Colors.grey.shade300,
                                ),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                onSelected: (val) async {
                                  if (dKey == 'CUSTOM') {
                                    final range = await showDateRangePicker(
                                      context: context,
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime(2030),
                                      initialDateRange: _customDateRange,
                                    );
                                    if (range != null) {
                                      setState(() {
                                        _customDateRange = range;
                                        _selectedDateFilter = 'CUSTOM';
                                      });
                                    }
                                  } else {
                                    setState(() => _selectedDateFilter = dKey);
                                  }
                                },
                              ),
                            );
                          }),

                          const SizedBox(width: 8),
                          Container(height: 20, width: 1, color: Colors.grey.shade300),
                          const SizedBox(width: 8),

                          ..._typeLabels.keys.map((key) {
                            final isSelected = _selectedTypeFilter == key;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6.0),
                              child: ChoiceChip(
                                label: Text(
                                  _typeLabels[key]!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                    color: isSelected ? const Color(0xFF0F172A) : Colors.grey.shade700,
                                  ),
                                ),
                                selected: isSelected,
                                selectedColor: const Color(0xFFE2E8F0),
                                backgroundColor: Colors.white,
                                side: BorderSide(
                                  color: isSelected ? const Color(0xFF94A3B8) : Colors.grey.shade300,
                                ),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                onSelected: (val) => setState(() => _selectedTypeFilter = key),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E293B), Color(0xFF334155)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF64748B).withOpacity(0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FILTERED TOTAL (${list.length} Items)',
                          style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          currencyFormat.format(totalAmount),
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    if (_selectedTypeFilter == 'income' || _selectedTypeFilter == 'expense') ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _selectedTypeFilter == 'income' ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _selectedTypeFilter == 'income' ? 'TOTAL IN' : 'TOTAL OUT',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                    ] else if (_selectedStatusFilter != 'ALL' || _selectedTypeFilter != 'ALL' || _selectedDateFilter != 'ALL' || _searchQuery.isNotEmpty) ...[
                      GestureDetector(
                        onTap: () {
                          _searchCtrl.clear();
                          setState(() {
                            _searchQuery = '';
                            _selectedStatusFilter = 'ALL';
                            _selectedTypeFilter = 'ALL';
                            _selectedDateFilter = 'ALL';
                            _customDateRange = null;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.refresh, size: 14, color: Colors.white),
                              SizedBox(width: 4),
                              Text('Reset Filters', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade300),
                            const SizedBox(height: 8),
                            Text(
                              'No matching entries found.',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(top: 4, bottom: 20),
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          final entry = list[index];
                          return EntryCard(
                            entry: entry,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => EditEntryScreen(entry: entry)),
                              );
                            },
                            onDelete: () async {
                              bool? confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Delete Entry'),
                                  content: Text('Are you sure you want to delete this entry (${entry.partyName ?? entry.type})?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, false),
                                      child: const Text('Cancel'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );

                              if (confirm == true) {
                                bool ok = await provider.deleteEntry(entry.id);
                                if (ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Entry deleted successfully!'), backgroundColor: Colors.red),
                                  );
                                }
                              }
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
