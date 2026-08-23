import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/entry.dart';
import '../models/party.dart';
import '../models/labour.dart';
import '../providers/app_provider.dart';
import '../widgets/searchable_select.dart';

class AddEntryScreen extends StatefulWidget {
  const AddEntryScreen({Key? key}) : super(key: key);

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedType = 'income';
  String _selectedStatus = 'pending'; // Default: Pending (Needs Review / To-Do Task)
  DateTime _selectedDate = DateTime.now();

  String? _selectedPartyName;
  String? _selectedTransferToParty;
  String? _selectedSiteName;
  String? _selectedAssetName;

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();

  bool _isSubmitting = false;

  final Map<String, String> _typeLabels = {
    'income': '💰 Income (Kamai / Collection)',
    'expense': '💸 Expense (Kharcha)',
    'labour_payout': '👷 Labour Payment (Upaad / Paid to Labourer)',
    'internal_transfer': '🔄 Internal Transfer (Partner to Partner)',
    'asset_lend': '🛠️ Asset Lend (Machine Deeya)',
    'asset_return': '🛠️ Asset Return (Machine Vapas)',
  };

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
    bool isLabour = _selectedType == 'labour_payout' || _selectedType == 'labour_advance' || _selectedType == 'labour_salary';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Entry'),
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
              // 1. Entry Status Selector (Pending To-Do vs Approved Direct)
              const Text('Entry Status (Default: Pending Review)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: Container(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        alignment: Alignment.center,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.access_time_rounded, size: 16),
                            SizedBox(width: 4),
                            Text('PENDING (To-Do)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                      ),
                      selected: _selectedStatus == 'pending',
                      selectedColor: Colors.amber.shade100,
                      labelStyle: TextStyle(color: _selectedStatus == 'pending' ? Colors.amber.shade900 : Colors.black87),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.amber.shade400)),
                      onSelected: (val) {
                        if (val) setState(() => _selectedStatus = 'pending');
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: Container(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        alignment: Alignment.center,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle_outline_rounded, size: 16),
                            SizedBox(width: 4),
                            Text('APPROVED (Instant)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                      ),
                      selected: _selectedStatus == 'approved',
                      selectedColor: Colors.green.shade100,
                      labelStyle: TextStyle(color: _selectedStatus == 'approved' ? Colors.green.shade900 : Colors.black87),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.green.shade400)),
                      onSelected: (val) {
                        if (val) setState(() => _selectedStatus = 'approved');
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 2. Transaction Type Dropdown Selector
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
                    value: _selectedType,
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
                  hint: 'Select or 1-tap create Labourer',
                  icon: Icons.engineering,
                  onTap: () async {
                    final selected = await SearchableSelectModal.showLabourPicker(
                      context: context,
                      title: 'Select Labourer',
                      selectedValue: _selectedPartyName,
                    );
                    if (selected != null) {
                      setState(() {
                        _selectedPartyName = selected;
                      });
                      final lab = provider.labourers.firstWhere(
                        (l) => l.name == selected,
                        orElse: () => LabourModel(id: '', name: '', dailyRate: 0.0, status: 'active'),
                      );
                      if (lab.dailyRate > 0 && _amountController.text.isEmpty) {
                        _amountController.text = lab.dailyRate.toStringAsFixed(0);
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

              // 9. Save Button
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

                            final entry = EntryModel(
                              id: '',
                              date: DateFormat('yyyy-MM-dd').format(_selectedDate),
                              type: _selectedType,
                              partyName: partyName,
                              siteName: _selectedSiteName,
                              amount: isAsset ? 0.0 : (double.tryParse(_amountController.text) ?? 0.0),
                              assetName: _selectedAssetName,
                              category: _categoryController.text.trim().isEmpty ? null : _categoryController.text.trim(),
                              description: description.isEmpty ? null : description,
                              status: _selectedStatus, // Saved based on user choice!
                              source: 'manual',
                            );

                            bool ok = await provider.addEntry(entry);

                            setState(() {
                              _isSubmitting = false;
                            });

                            if (ok && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(_selectedStatus == 'pending' ? 'Entry saved as PENDING To-Do Item!' : 'Entry approved and saved!'),
                                  backgroundColor: _selectedStatus == 'pending' ? Colors.orange.shade800 : Colors.green,
                                ),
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
                      : const Text('SAVE ENTRY', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
