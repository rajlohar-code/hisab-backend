import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/entry.dart';
import '../models/party.dart';
import '../providers/app_provider.dart';
import '../widgets/searchable_select.dart';

class EditEntryScreen extends StatefulWidget {
  final EntryModel entry;
  const EditEntryScreen({Key? key, required this.entry}) : super(key: key);

  @override
  State<EditEntryScreen> createState() => _EditEntryScreenState();
}

class _EditEntryScreenState extends State<EditEntryScreen> {
  final _formKey = GlobalKey<FormState>();

  late String _selectedType;
  late String _selectedStatus;
  late DateTime _selectedDate;

  String? _selectedPartyName;
  String? _selectedTransferToParty;
  String? _selectedSiteName;
  String? _selectedAssetName;

  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late TextEditingController _categoryController;

  bool _isSubmitting = false;

  final Map<String, String> _typeLabels = {
    'income': '💰 Income (Kamai / Collection)',
    'expense': '💸 Expense (Kharcha)',
    'labour_advance': '👷 Labour Advance',
    'labour_salary': '👷 Labour Salary',
    'internal_transfer': '🔄 Internal Transfer (Partner to Partner)',
    'asset_lend': '🛠️ Asset Lend (Machine Deeya)',
    'asset_return': '🛠️ Asset Return (Machine Vapas)',
  };

  final List<String> _statuses = ['pending', 'approved', 'rejected'];

  @override
  void initState() {
    super.initState();
    _selectedType = widget.entry.type;
    _selectedStatus = widget.entry.status;
    _selectedDate = DateTime.tryParse(widget.entry.date) ?? DateTime.now();

    _selectedPartyName = widget.entry.partyName;
    _selectedSiteName = widget.entry.siteName;
    _selectedAssetName = widget.entry.assetName;

    _amountController = TextEditingController(text: widget.entry.amount > 0 ? widget.entry.amount.toStringAsFixed(0) : '');
    _descriptionController = TextEditingController(text: widget.entry.description ?? '');
    _categoryController = TextEditingController(text: widget.entry.category ?? '');
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    bool isAsset = _selectedType == 'asset_lend' || _selectedType == 'asset_return';
    bool isTransfer = _selectedType == 'internal_transfer';
    bool isLabour = _selectedType == 'labour_advance' || _selectedType == 'labour_salary';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Transaction Entry'),
        backgroundColor: Colors.indigo.shade800,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Transaction Status Switcher (Pending / Approved / Rejected)
              const Text('Transaction Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.swap_calls),
                ),
                items: _statuses.map((String s) {
                  return DropdownMenuItem<String>(
                    value: s,
                    child: Text(
                      s.toUpperCase(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: s == 'approved' ? Colors.green : (s == 'pending' ? Colors.orange : Colors.red),
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (String? val) {
                  if (val != null) {
                    setState(() {
                      _selectedStatus = val;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              // 2. Transaction Category Dropdown Selector
              const Text('Transaction Category', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.indigo.shade300, width: 1.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _typeLabels.containsKey(_selectedType) ? _selectedType : 'income',
                    items: _typeLabels.entries.map((e) {
                      return DropdownMenuItem<String>(
                        value: e.key,
                        child: Text(e.value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedType = val;
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3. Date Picker Row
              Row(
                children: [
                  Expanded(
                    child: Text('Date: ${DateFormat('yyyy-MM-dd').format(_selectedDate)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        setState(() {
                          _selectedDate = picked;
                        });
                      }
                    },
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: const Text('Change Date'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 4. Amount Field (HIDDEN for Asset Lend / Return)
              if (!isAsset) ...[
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Amount (₹) *',
                    prefixText: '₹ ',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Please enter amount';
                    if (double.tryParse(val) == null) return 'Enter a valid number';
                    return null;
                  },
                ),
                const SizedBox(height: 14),
              ],

              // 5. Asset Name Selector (Shown ONLY for Asset Lend / Return)
              if (isAsset) ...[
                _buildSelectorTile(
                  label: 'Asset / Machine Name *',
                  value: _selectedAssetName,
                  hint: 'Select or create asset (e.g. JCB, Mixer)',
                  icon: Icons.build,
                  onTap: () async {
                    final selected = await SearchableSelectModal.showAssetPicker(
                      context: context,
                      title: 'Select Asset',
                      selectedValue: _selectedAssetName,
                    );
                    if (selected != null) {
                      setState(() {
                        _selectedAssetName = selected;
                      });
                    }
                  },
                ),
                const SizedBox(height: 14),
              ],

              // 6. Party Selectors depending on Type
              if (isTransfer) ...[
                _buildSelectorTile(
                  label: 'Transfer From (Partner A) *',
                  value: _selectedPartyName,
                  hint: 'Select or create Partner who gave money',
                  icon: Icons.person_outline,
                  onTap: () async {
                    final selected = await SearchableSelectModal.showPartyPicker(
                      context: context,
                      title: 'Select Transfer From Partner',
                      selectedValue: _selectedPartyName,
                      filterRole: 'partner',
                    );
                    if (selected != null) {
                      setState(() {
                        _selectedPartyName = selected;
                      });
                    }
                  },
                ),
                const SizedBox(height: 14),
                _buildSelectorTile(
                  label: 'Transfer To (Partner B) *',
                  value: _selectedTransferToParty,
                  hint: 'Select or create Partner who received money',
                  icon: Icons.person_outline,
                  onTap: () async {
                    final selected = await SearchableSelectModal.showPartyPicker(
                      context: context,
                      title: 'Select Transfer To Partner',
                      selectedValue: _selectedTransferToParty,
                      filterRole: 'partner',
                    );
                    if (selected != null) {
                      setState(() {
                        _selectedTransferToParty = selected;
                      });
                    }
                  },
                ),
                const SizedBox(height: 14),
              ] else if (isLabour) ...[
                _buildSelectorTile(
                  label: 'Labour Name *',
                  value: _selectedPartyName,
                  hint: 'Select or create Labourer',
                  icon: Icons.engineering,
                  onTap: () async {
                    final selected = await SearchableSelectModal.showPartyPicker(
                      context: context,
                      title: 'Select Labourer',
                      selectedValue: _selectedPartyName,
                      filterRole: 'labour',
                    );
                    if (selected != null) {
                      setState(() {
                        _selectedPartyName = selected;
                      });
                      final lab = provider.parties.firstWhere((p) => p.name == selected, orElse: () => PartyModel(id: '', name: '', type: ''));
                      if (lab.dailyRate > 0 && _amountController.text.isEmpty) {
                        _amountController.text = lab.dailyRate.toStringAsFixed(0);
                      } else if (lab.monthlyRate > 0 && _amountController.text.isEmpty) {
                        _amountController.text = lab.monthlyRate.toStringAsFixed(0);
                      }
                    }
                  },
                ),
                const SizedBox(height: 14),
              ] else ...[
                _buildSelectorTile(
                  label: _selectedType == 'income'
                      ? 'Party / Customer Name'
                      : (_selectedType == 'expense' ? 'Paid By (Person Name)' : 'Person / Party Name'),
                  value: _selectedPartyName,
                  hint: 'Search or 1-tap create party...',
                  icon: Icons.person,
                  onTap: () async {
                    final selected = await SearchableSelectModal.showPartyPicker(
                      context: context,
                      title: 'Select Party / Person',
                      selectedValue: _selectedPartyName,
                      filterRole: _selectedType == 'income' ? 'customer' : null,
                    );
                    if (selected != null) {
                      setState(() {
                        _selectedPartyName = selected;
                      });
                    }
                  },
                ),
                const SizedBox(height: 14),
              ],

              // 7. Site / Project Selector
              _buildSelectorTile(
                label: 'Site / Project Name',
                value: _selectedSiteName,
                hint: 'Select or 1-tap create site...',
                icon: Icons.location_on,
                onTap: () async {
                  final selected = await SearchableSelectModal.showSitePicker(
                    context: context,
                    title: 'Select Site / Project',
                    selectedValue: _selectedSiteName,
                  );
                  if (selected != null) {
                    setState(() {
                      _selectedSiteName = selected;
                    });
                  }
                },
              ),
              const SizedBox(height: 14),

              // 8. Description Field
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: _selectedType == 'expense' ? 'Why this expense? (Notes) *' : 'Description / Notes',
                  border: const OutlineInputBorder(),
                ),
                validator: (val) {
                  if (_selectedType == 'expense' && (val == null || val.trim().isEmpty)) {
                    return 'Please enter why this expense was made';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // 9. Save Changes Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSubmitting
                      ? null
                      : () async {
                          if (isAsset && (_selectedAssetName == null || _selectedAssetName!.isEmpty)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please select or create an asset!'), backgroundColor: Colors.red),
                            );
                            return;
                          }

                          if (_formKey.currentState!.validate()) {
                            setState(() {
                              _isSubmitting = true;
                            });

                            String? partyName = _selectedPartyName;
                            String? description = _descriptionController.text.trim();
                            if (isTransfer) {
                              description = 'Transfer: From ${_selectedPartyName ?? "A"} to ${_selectedTransferToParty ?? "B"}. $description';
                            }

                            final updatedEntry = EntryModel(
                              id: widget.entry.id,
                              date: DateFormat('yyyy-MM-dd').format(_selectedDate),
                              type: _selectedType,
                              partyName: partyName,
                              siteName: _selectedSiteName,
                              amount: isAsset ? 0.0 : (double.tryParse(_amountController.text) ?? 0.0),
                              assetName: _selectedAssetName,
                              category: _categoryController.text.trim().isEmpty ? null : _categoryController.text.trim(),
                              description: description.isEmpty ? null : description,
                              status: _selectedStatus,
                              source: widget.entry.source,
                              rawMessage: widget.entry.rawMessage,
                            );

                            bool ok = await provider.updateEntry(widget.entry.id, updatedEntry);

                            setState(() {
                              _isSubmitting = false;
                            });

                            if (ok && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Entry updated successfully!'), backgroundColor: Colors.green),
                              );
                              Navigator.pop(context);
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo.shade800,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('UPDATE ENTRY', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectorTile({
    required String label,
    required String? value,
    required String hint,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
        const SizedBox(height: 4),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(10),
              color: Colors.grey.shade50,
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.indigo.shade700, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    value != null && value.isNotEmpty ? value : hint,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: value != null && value.isNotEmpty ? FontWeight.bold : FontWeight.normal,
                      color: value != null && value.isNotEmpty ? Colors.black : Colors.grey.shade600,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
