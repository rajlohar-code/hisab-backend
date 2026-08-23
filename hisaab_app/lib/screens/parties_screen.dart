import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/party.dart';
import '../providers/app_provider.dart';
import 'party_detail_screen.dart';

class PartiesScreen extends StatefulWidget {
  const PartiesScreen({Key? key}) : super(key: key);

  @override
  State<PartiesScreen> createState() => _PartiesScreenState();
}

class _PartiesScreenState extends State<PartiesScreen> {
  String _selectedFilterRole = 'ALL';

  void _showPartyDialog({PartyModel? party}) {
    final nameCtrl = TextEditingController(text: party?.name ?? '');
    final phoneCtrl = TextEditingController(text: party?.phone ?? '');
    final suppliesCtrl = TextEditingController(text: party?.suppliesItem ?? '');
    final rateCtrl = TextEditingController(
      text: (party?.dailyRate ?? 0) > 0
          ? party!.dailyRate.toStringAsFixed(0)
          : ((party?.monthlyRate ?? 0) > 0 ? party!.monthlyRate.toStringAsFixed(0) : ''),
    );

    String selectedType = party?.type ?? 'customer';
    String? selectedSalaryType = party?.salaryType ?? (selectedType == 'labour' ? 'daily' : null);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(party == null ? 'Add New Party / Person' : 'Edit Party'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Party / Person Name *', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(labelText: 'Role / Type *', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'customer', child: Text('CUSTOMER')),
                    DropdownMenuItem(value: 'supplier', child: Text('SUPPLIER')),
                    DropdownMenuItem(value: 'partner', child: Text('BUSINESS PARTNER')),
                    DropdownMenuItem(value: 'manager', child: Text('MANAGER')),
                    DropdownMenuItem(value: 'other', child: Text('OTHER')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() {
                        selectedType = val;
                        if (val == 'labour' && selectedSalaryType == null) {
                          selectedSalaryType = 'daily';
                        }
                      });
                    }
                  },
                ),
                if (selectedType == 'supplier') ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: suppliesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Supplies Item (e.g. Plywood, Cement, Hardware)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                if (selectedType == 'labour') ...[
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selectedSalaryType,
                    decoration: const InputDecoration(labelText: 'Salary Rate Type', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'daily', child: Text('DAILY (Per Day ₹ Rate)')),
                      DropdownMenuItem(value: 'monthly', child: Text('MONTHLY (Per Month ₹ Salary)')),
                    ],
                    onChanged: (val) {
                      setDialogState(() {
                        selectedSalaryType = val;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: rateCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: selectedSalaryType == 'daily' ? 'Daily Rate (₹/day)' : 'Monthly Salary (₹/month)',
                      prefixText: '₹ ',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ]
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isNotEmpty) {
                  final rate = double.tryParse(rateCtrl.text.trim()) ?? 0.0;
                  final p = PartyModel(
                    id: party?.id ?? '',
                    name: nameCtrl.text.trim(),
                    type: selectedType,
                    phone: phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
                    salaryType: selectedType == 'labour' ? selectedSalaryType : null,
                    dailyRate: selectedSalaryType == 'daily' ? rate : 0.0,
                    monthlyRate: selectedSalaryType == 'monthly' ? rate : 0.0,
                    suppliesItem: selectedType == 'supplier' && suppliesCtrl.text.trim().isNotEmpty ? suppliesCtrl.text.trim() : null,
                  );

                  final provider = Provider.of<AppProvider>(context, listen: false);
                  if (party == null) {
                    await provider.createParty(p);
                  } else {
                    await provider.updateParty(party.id, p);
                  }

                  if (mounted) {
                    Navigator.pop(ctx);
                  }
                }
              },
              child: Text(party == null ? 'Add Party' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Parties & Directory', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0.5,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPartyDialog(),
        backgroundColor: const Color(0xFF0D9488),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Party', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          List<PartyModel> parties = provider.parties;

          if (_selectedFilterRole != 'ALL') {
            final filter = _selectedFilterRole.toLowerCase();
            parties = parties.where((p) => p.type.toLowerCase() == filter || p.type.toLowerCase() == 'both').toList();
          }

          final roles = ['ALL', 'CUSTOMER', 'SUPPLIER', 'PARTNER', 'MANAGER'];

          return Column(
            children: [
              // Role Filter Chips Bar
              Container(
                height: 50,
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: roles.length,
                  itemBuilder: (context, idx) {
                    final role = roles[idx];
                    final isSelected = _selectedFilterRole == role;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6.0),
                      child: FilterChip(
                        label: Text(
                          role,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: const Color(0xFF0D9488),
                        backgroundColor: const Color(0xFFF1F5F9),
                        checkmarkColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        onSelected: (bool selected) {
                          setState(() {
                            _selectedFilterRole = role;
                          });
                        },
                      ),
                    );
                  },
                ),
              ),

              // Party List
              Expanded(
                child: parties.isEmpty
                    ? Center(
                        child: Text(
                          _selectedFilterRole == 'ALL'
                              ? 'No parties created yet. Tap + to create one!'
                              : 'No ${_selectedFilterRole.toLowerCase()}s found.',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: parties.length,
                        itemBuilder: (context, index) {
                          final p = parties[index];
                          String subtitle = p.type.toUpperCase();

                          if (p.type == 'supplier' && p.suppliesItem != null && p.suppliesItem!.isNotEmpty) {
                            subtitle += ' • Supplies: ${p.suppliesItem}';
                          } else if (p.salaryType != null) {
                            subtitle += ' • ₹${p.salaryType == "daily" ? p.dailyRate : p.monthlyRate}/${p.salaryType}';
                          }

                          if (p.phone != null && p.phone!.isNotEmpty) {
                            subtitle += ' • ${p.phone}';
                          }

                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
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
                              borderRadius: BorderRadius.circular(14),
                              child: ListTile(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => PartyDetailScreen(party: p)),
                                  );
                                },
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                leading: CircleAvatar(
                                  backgroundColor: const Color(0xFFCCFBF1),
                                  child: Text(
                                    p.name.substring(0, 1).toUpperCase(),
                                    style: const TextStyle(color: Color(0xFF0D9488), fontWeight: FontWeight.bold),
                                  ),
                                ),
                                title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A))),
                                subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: () => _showPartyDialog(party: p),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEEF2FF),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Icon(Icons.edit_outlined, color: Color(0xFF4F46E5), size: 18),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    InkWell(
                                      onTap: () async {
                                        bool? confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: const Text('Delete Party'),
                                            content: Text('Are you sure you want to delete ${p.name}?'),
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
                                          await provider.deleteParty(p.id);
                                        }
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEF2F2),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 18),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                                  ],
                                ),
                              ),
                            ),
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
