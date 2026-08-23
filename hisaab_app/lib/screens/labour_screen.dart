import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/labour.dart';
import '../models/entry.dart';
import '../providers/app_provider.dart';
import '../services/api_service.dart';

class LabourScreen extends StatefulWidget {
  const LabourScreen({Key? key}) : super(key: key);

  @override
  State<LabourScreen> createState() => _LabourScreenState();
}

class _LabourScreenState extends State<LabourScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedStatusFilter = 'ACTIVE';
  DateTime _attendanceDate = DateTime.now();
  Map<String, String> _dailyAttendanceMap = {}; // labour_id -> status
  bool _loadingAtt = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadTodayAttendance();
  }

  Future<void> _loadTodayAttendance() async {
    setState(() => _loadingAtt = true);
    final dateStr = DateFormat('yyyy-MM-dd').format(_attendanceDate);
    final attList = await ApiService.fetchAttendance(dateStr: dateStr);
    Map<String, String> map = {};
    for (var a in attList) {
      if (a['labour_id'] != null && a['status'] != null) {
        map[a['labour_id'].toString()] = a['status'].toString();
      }
    }
    setState(() {
      _dailyAttendanceMap = map;
      _loadingAtt = false;
    });
  }

  void _showAddEditLabourDialog({LabourModel? labour}) {
    final nameCtrl = TextEditingController(text: labour?.name ?? '');
    final phoneCtrl = TextEditingController(text: labour?.phone ?? '');
    final rateCtrl = TextEditingController(
      text: (labour?.dailyRate ?? 0) > 0 ? labour!.dailyRate.toStringAsFixed(0) : '',
    );
    String status = labour?.status ?? 'active';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(labour == null ? 'Add New Labourer' : 'Edit Labour Profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Labourer Name *', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: rateCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Daily Wage Rate (₹ / Day) *',
                    prefixText: '₹ ',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'active', child: Text('ACTIVE (Working at Site)')),
                    DropdownMenuItem(value: 'gaon', child: Text('GAON / INACTIVE (On Leave)')),
                  ],
                  onChanged: (val) {
                    if (val != null) setDialogState(() => status = val);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isNotEmpty) {
                  final rate = double.tryParse(rateCtrl.text.trim()) ?? 0.0;
                  final payload = {
                    'name': nameCtrl.text.trim(),
                    'phone': phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
                    'rate_type': 'daily',
                    'daily_rate': rate,
                    'status': status,
                  };

                  final provider = Provider.of<AppProvider>(context, listen: false);
                  if (labour == null) {
                    await provider.createLabourer(payload);
                  } else {
                    await provider.updateLabourer(labour.id, payload);
                  }

                  if (mounted) Navigator.pop(ctx);
                }
              },
              child: Text(labour == null ? 'Add Labour' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  void _showUpaadHisaabDialog(LabourModel labour) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );

    final summaryData = await ApiService.fetchLabourSummary(labour.id);
    if (mounted) Navigator.pop(context); // close loader

    if (summaryData == null || summaryData['summary'] == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to load Hisaab summary.')));
      }
      return;
    }

    final s = summaryData['summary'];
    final double totalEarned = (s['total_earned'] as num).toDouble();
    final double totalUpaad = (s['total_paid_upaad'] as num).toDouble();
    final double netPayable = (s['net_payable'] as num).toDouble();
    final double days = (s['total_present_days'] as num).toDouble();

    final currency = NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${labour.name} - Upaad & Hisaab Tally'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Days Worked:', style: TextStyle(color: Colors.grey)),
                        Text('$days Days', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Daily Rate:', style: TextStyle(color: Colors.grey)),
                        Text('₹${labour.dailyRate.toStringAsFixed(0)}/day', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Wage Earned:', style: TextStyle(fontWeight: FontWeight.w600)),
                        Text(currency.format(totalEarned), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF10B981))),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Paid / Upaad:', style: TextStyle(fontWeight: FontWeight.w600)),
                        Text(currency.format(totalUpaad), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFEF4444))),
                      ],
                    ),
                    const Divider(thickness: 1.5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('NET PAYABLE:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text(
                          currency.format(netPayable),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: netPayable >= 0 ? const Color(0xFF4F46E5) : const Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: () async {
                  // Pay Salary / Settle Hisaab
                  Navigator.pop(ctx);
                  final amountCtrl = TextEditingController(text: netPayable > 0 ? netPayable.toStringAsFixed(0) : '');
                  final siteCtrl = TextEditingController();

                  showDialog(
                    context: context,
                    builder: (pCtx) => AlertDialog(
                      title: Text('Settle Hisaab for ${labour.name}'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            controller: amountCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Payout Amount (₹) *', prefixText: '₹ ', border: OutlineInputBorder()),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: siteCtrl,
                            decoration: const InputDecoration(labelText: 'Tag Site (Optional)', border: OutlineInputBorder()),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(pCtx), child: const Text('Cancel')),
                        ElevatedButton(
                          onPressed: () async {
                            final amt = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
                            if (amt > 0) {
                              final entry = EntryModel(
                                id: '',
                                date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
                                type: 'labour_payout',
                                partyName: labour.name,
                                siteName: siteCtrl.text.trim().isEmpty ? null : siteCtrl.text.trim(),
                                amount: amt,
                                description: 'Hisaab Settlement Payment',
                                status: 'approved',
                                source: 'manual',
                              );
                              final provider = Provider.of<AppProvider>(context, listen: false);
                              await provider.addEntry(entry);
                              if (mounted) {
                                Navigator.pop(pCtx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Hisaab settled! ₹$amt payment recorded.'), backgroundColor: Colors.green),
                                );
                              }
                            }
                          },
                          child: const Text('Confirm Payment'),
                        )
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.payments_rounded),
                label: const Text('Settle Hisaab (Pay Salary)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 44),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Labour & Attendance Hub', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0.5,
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF4F46E5),
          unselectedLabelColor: const Color(0xFF64748B),
          indicatorColor: const Color(0xFF4F46E5),
          indicatorWeight: 3,
          tabs: const [
            Tab(icon: Icon(Icons.badge_rounded), text: 'Directory & Hisaab'),
            Tab(icon: Icon(Icons.how_to_reg_rounded), text: '1-Tap Attendance'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditLabourDialog(),
        backgroundColor: const Color(0xFF4F46E5),
        icon: const Icon(Icons.person_add_rounded, color: Colors.white),
        label: const Text('Add Labourer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          List<LabourModel> labourers = provider.labourers;

          return TabBarView(
            controller: _tabController,
            children: [
              // TAB 1: Labourers Directory & Upaad Tally
              _buildDirectoryTab(provider, labourers),

              // TAB 2: 1-Tap Daily Attendance Matrix
              _buildAttendanceTab(provider, labourers),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDirectoryTab(AppProvider provider, List<LabourModel> labourers) {
    if (_selectedStatusFilter != 'ALL') {
      final filter = _selectedStatusFilter.toLowerCase();
      labourers = labourers.where((l) => l.status.toLowerCase() == filter).toList();
    }

    final filters = ['ACTIVE', 'GAON', 'ALL'];

    return Column(
      children: [
        // Filter Chips
        Container(
          height: 50,
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: filters.length,
            itemBuilder: (context, idx) {
              final filter = filters[idx];
              final isSelected = _selectedStatusFilter == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 6.0),
                child: FilterChip(
                  label: Text(
                    filter == 'GAON' ? 'GAON / INACTIVE' : filter,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: const Color(0xFF4F46E5),
                  backgroundColor: const Color(0xFFF1F5F9),
                  checkmarkColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  onSelected: (bool selected) {
                    setState(() {
                      _selectedStatusFilter = filter;
                    });
                  },
                ),
              );
            },
          ),
        ),

        // List
        Expanded(
          child: labourers.isEmpty
              ? Center(
                  child: Text(
                    _selectedStatusFilter == 'ALL'
                        ? 'No labourers added yet. Tap + to add one!'
                        : 'No labourers in status: $_selectedStatusFilter',
                    style: const TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: labourers.length,
                  itemBuilder: (context, index) {
                    final l = labourers[index];
                    final isGaon = l.status == 'gaon';

                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF64748B).withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          )
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          onTap: () => _showUpaadHisaabDialog(l), // 1-Tap click card opens Upaad Hisaab Tally!
                          child: Padding(
                            padding: const EdgeInsets.all(14.0),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: isGaon ? const Color(0xFFFEF3C7) : const Color(0xFFEEF2FF),
                                      child: Icon(
                                        isGaon ? Icons.flight_takeoff_rounded : Icons.construction_rounded,
                                        color: isGaon ? const Color(0xFFD97706) : const Color(0xFF4F46E5),
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            l.name,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '₹${l.dailyRate.toStringAsFixed(0)} / Day ${l.phone != null && l.phone!.isNotEmpty ? "• ${l.phone}" : ""}',
                                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Status Badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isGaon ? const Color(0xFFFEF3C7) : const Color(0xFFD1FAE5),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        isGaon ? 'GAON' : 'ACTIVE',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: isGaon ? const Color(0xFF92400E) : const Color(0xFF065F46),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                const Divider(height: 1),
                                const SizedBox(height: 8),

                                // Action Row
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    TextButton.icon(
                                      onPressed: () => _showUpaadHisaabDialog(l),
                                      icon: const Icon(Icons.account_balance_wallet_outlined, size: 16),
                                      label: const Text('View Upaad & Settle', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    ),
                                    Row(
                                      children: [
                                        // 1-Tap Toggle Active / Gaon
                                        IconButton(
                                          icon: Icon(
                                            isGaon ? Icons.person_add_alt_1_rounded : Icons.directions_bus_rounded,
                                            color: isGaon ? Colors.green : Colors.orange,
                                            size: 20,
                                          ),
                                          tooltip: isGaon ? 'Re-activate (Return from Gaon)' : 'Mark as Gaon',
                                          onPressed: () async {
                                            final newStatus = isGaon ? 'active' : 'gaon';
                                            await provider.updateLabourer(l.id, {'status': newStatus});
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.edit_outlined, color: Color(0xFF4F46E5), size: 20),
                                          onPressed: () => _showAddEditLabourDialog(labour: l),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 20),
                                          onPressed: () async {
                                            bool? confirm = await showDialog<bool>(
                                              context: context,
                                              builder: (ctx) => AlertDialog(
                                                title: const Text('Delete Labourer'),
                                                content: Text('Are you sure you want to delete ${l.name}?'),
                                                actions: [
                                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                                  ElevatedButton(
                                                    onPressed: () => Navigator.pop(ctx, true),
                                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                                    child: const Text('Delete'),
                                                  ),
                                                ],
                                              ),
                                            );
                                            if (confirm == true) {
                                              await provider.deleteLabourer(l.id);
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAttendanceTab(AppProvider provider, List<LabourModel> labourers) {
    final activeLabourers = labourers.where((l) => l.status == 'active').toList();

    return Column(
      children: [
        // Date Selector Bar
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Date: ${DateFormat('EEE, dd MMM yyyy').format(_attendanceDate)}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _attendanceDate,
                    firstDate: DateTime(2025),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) {
                    setState(() => _attendanceDate = picked);
                    await _loadTodayAttendance();
                  }
                },
                icon: const Icon(Icons.calendar_today_rounded, size: 16),
                label: const Text('Change Date'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEEF2FF),
                  foregroundColor: const Color(0xFF4F46E5),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        // Attendance List
        Expanded(
          child: _loadingAtt
              ? const Center(child: CircularProgressIndicator())
              : activeLabourers.isEmpty
                  ? const Center(child: Text('No active labourers at site today.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: activeLabourers.length,
                      itemBuilder: (context, index) {
                        final l = activeLabourers[index];
                        final currentStatus = _dailyAttendanceMap[l.id] ?? 'present';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    l.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                                  ),
                                  Text(
                                    'Rate: ₹${l.dailyRate.toStringAsFixed(0)}/day',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // 1-Tap Attendance Status Pills
                              Row(
                                children: [
                                  _buildAttPill(l.id, 'present', 'P (Full Day)', const Color(0xFF10B981), currentStatus),
                                  const SizedBox(width: 6),
                                  _buildAttPill(l.id, 'half_day', 'HD (Half)', const Color(0xFFF59E0B), currentStatus),
                                  const SizedBox(width: 6),
                                  _buildAttPill(l.id, 'absent', 'A (Absent)', const Color(0xFFEF4444), currentStatus),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildAttPill(String labourId, String statusKey, String label, Color color, String currentStatus) {
    final isSelected = currentStatus == statusKey;

    return Expanded(
      child: InkWell(
        onTap: () async {
          setState(() {
            _dailyAttendanceMap[labourId] = statusKey;
          });
          final dateStr = DateFormat('yyyy-MM-dd').format(_attendanceDate);
          await ApiService.markAttendance({
            'labour_id': labourId,
            'date': dateStr,
            'status': statusKey,
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? color : color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.4)),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
