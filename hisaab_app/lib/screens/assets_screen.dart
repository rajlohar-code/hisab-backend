import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/asset.dart';
import '../providers/app_provider.dart';

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({Key? key}) : super(key: key);

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
  String _selectedStatusFilter = 'ALL';

  void _showAssetDialog({AssetModel? asset}) {
    final nameCtrl = TextEditingController(text: asset?.assetName ?? '');
    String status = asset?.status ?? 'available';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(asset == null ? 'Add New Asset / Machine' : 'Edit Asset'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Asset / Machine Name *', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: status,
                decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'available', child: Text('AVAILABLE')),
                  DropdownMenuItem(value: 'lended', child: Text('LENDED / ISSUED')),
                  DropdownMenuItem(value: 'maintenance', child: Text('UNDER MAINTENANCE')),
                ],
                onChanged: (val) {
                  if (val != null) setDialogState(() => status = val);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isNotEmpty) {
                  final a = AssetModel(
                    id: asset?.id ?? '',
                    assetName: nameCtrl.text.trim(),
                    status: status,
                  );

                  final provider = Provider.of<AppProvider>(context, listen: false);
                  if (asset == null) {
                    await provider.createAsset(a);
                  } else {
                    await provider.updateAsset(asset.id, a);
                  }

                  if (mounted) Navigator.pop(ctx);
                }
              },
              child: Text(asset == null ? 'Add Asset' : 'Save Changes'),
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
        title: const Text('Asset Lending Tracker', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0.5,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAssetDialog(),
        backgroundColor: const Color(0xFF0EA5E9),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Asset', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          List<AssetModel> assets = provider.assets;

          if (_selectedStatusFilter != 'ALL') {
            final filter = _selectedStatusFilter.toLowerCase();
            assets = assets.where((a) => a.status.toLowerCase() == filter).toList();
          }

          final statusFilters = ['ALL', 'AVAILABLE', 'LENDED', 'MAINTENANCE'];

          return Column(
            children: [
              // Status Filter Chips
              Container(
                height: 50,
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: statusFilters.length,
                  itemBuilder: (context, idx) {
                    final status = statusFilters[idx];
                    final isSelected = _selectedStatusFilter == status;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6.0),
                      child: FilterChip(
                        label: Text(
                          status,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: const Color(0xFF0EA5E9),
                        backgroundColor: const Color(0xFFF1F5F9),
                        checkmarkColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        onSelected: (bool selected) {
                          setState(() {
                            _selectedStatusFilter = status;
                          });
                        },
                      ),
                    );
                  },
                ),
              ),

              // Asset List
              Expanded(
                child: assets.isEmpty
                    ? Center(
                        child: Text(
                          _selectedStatusFilter == 'ALL'
                              ? 'No assets logged yet. Tap + to add an asset or machine!'
                              : 'No assets found with status: $_selectedStatusFilter',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: assets.length,
                        itemBuilder: (context, index) {
                          final asset = assets[index];
                          final isLended = asset.status == 'lended';
                          final isMaintenance = asset.status == 'maintenance';

                          Color badgeColor = const Color(0xFFD1FAE5);
                          Color textColor = const Color(0xFF065F46);
                          if (isLended) {
                            badgeColor = const Color(0xFFFEF3C7);
                            textColor = const Color(0xFF92400E);
                          } else if (isMaintenance) {
                            badgeColor = const Color(0xFFFEE2E2);
                            textColor = const Color(0xFF991B1B);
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
                                onTap: () => _showAssetDialog(asset: asset), // 1-tap click card to edit asset!
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                leading: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: badgeColor,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(Icons.handyman_rounded, color: textColor, size: 22),
                                ),
                                title: Text(asset.assetName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A))),
                                subtitle: Text(
                                  isLended
                                      ? 'Lended to: ${asset.currentPartyName ?? "Party"} ${asset.currentSiteName != null && asset.currentSiteName!.isNotEmpty ? "(${asset.currentSiteName})" : ""}'
                                      : (isMaintenance ? 'Under Repairs / Maintenance' : 'Available / Ready for Use'),
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: badgeColor,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        asset.status.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    InkWell(
                                      onTap: () async {
                                        bool? confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: const Text('Delete Asset'),
                                            content: Text('Are you sure you want to delete asset ${asset.assetName}?'),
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
                                          await provider.deleteAsset(asset.id);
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
