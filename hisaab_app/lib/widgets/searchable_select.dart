import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/party.dart';
import '../models/site.dart';
import '../models/asset.dart';
import '../models/labour.dart';
import '../providers/app_provider.dart';

enum SelectType { party, site, asset, labour }

class SearchableSelectModal {
  static Future<String?> showLabourPicker({
    required BuildContext context,
    required String title,
    String? selectedValue,
  }) async {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _LabourSearchWidget(
        title: title,
        selectedValue: selectedValue,
      ),
    );
  }

  static Future<String?> showPartyPicker({
    required BuildContext context,
    required String title,
    String? selectedValue,
    String? filterRole, // 'labour', 'partner', 'customer', 'supplier', etc.
  }) async {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _PartySearchWidget(
        title: title,
        selectedValue: selectedValue,
        filterRole: filterRole,
      ),
    );
  }

  static Future<String?> showSitePicker({
    required BuildContext context,
    required String title,
    String? selectedValue,
  }) async {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _SiteSearchWidget(
        title: title,
        selectedValue: selectedValue,
      ),
    );
  }

  static Future<String?> showAssetPicker({
    required BuildContext context,
    required String title,
    String? selectedValue,
  }) async {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _AssetSearchWidget(
        title: title,
        selectedValue: selectedValue,
      ),
    );
  }
}

// --- PARTY SEARCH & 1-TAP INLINE CREATE WIDGET ---
class _PartySearchWidget extends StatefulWidget {
  final String title;
  final String? selectedValue;
  final String? filterRole;

  const _PartySearchWidget({
    Key? key,
    required this.title,
    this.selectedValue,
    this.filterRole,
  }) : super(key: key);

  @override
  State<_PartySearchWidget> createState() => _PartySearchWidgetState();
}

class _PartySearchWidgetState extends State<_PartySearchWidget> {
  String _query = '';
  bool _isCreating = false;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    List<PartyModel> list = provider.parties;

    if (widget.filterRole != null && widget.filterRole!.isNotEmpty) {
      list = list.where((p) => p.type == widget.filterRole || p.type == 'both').toList();
    }

    if (_query.isNotEmpty) {
      list = list.where((p) => p.name.toLowerCase().contains(_query.toLowerCase())).toList();
    }

    final trimmedQuery = _query.trim();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20,
        left: 16,
        right: 16,
      ),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                )
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search or type name to create...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (val) {
                setState(() {
                  _query = val;
                });
              },
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                children: [
                  ...list.map((p) {
                    final selected = p.name == widget.selectedValue;
                    return ListTile(
                      title: Text(p.name, style: TextStyle(fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
                      subtitle: Text(p.type.toUpperCase(), style: const TextStyle(fontSize: 11, color: Colors.indigo)),
                      trailing: selected ? const Icon(Icons.check_circle, color: Colors.green) : null,
                      onTap: () => Navigator.pop(context, p.name),
                    );
                  }).toList(),
                  if (trimmedQuery.isNotEmpty) ...[
                    const Divider(height: 20),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text('Not found? Create in 1-tap:', style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 6),
                    _buildInlineCreateTile(context, provider, trimmedQuery, 'customer', '➕ Create Customer "$trimmedQuery"', Colors.green),
                    _buildInlineCreateTile(context, provider, trimmedQuery, 'supplier', '➕ Create Supplier "$trimmedQuery"', Colors.orange),
                    _buildInlineCreateTile(context, provider, trimmedQuery, 'labour', '➕ Create Labourer "$trimmedQuery"', Colors.purple),
                    _buildInlineCreateTile(context, provider, trimmedQuery, 'partner', '➕ Create Business Partner "$trimmedQuery"', Colors.blue),
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInlineCreateTile(BuildContext context, AppProvider provider, String name, String type, String label, Color color) {
    return ListTile(
      dense: true,
      leading: Icon(Icons.add_circle_outline, color: color),
      title: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
      onTap: _isCreating
          ? null
          : () async {
              setState(() {
                _isCreating = true;
              });
              final newParty = PartyModel(id: '', name: name, type: type);
              final created = await provider.createParty(newParty);
              if (mounted) {
                Navigator.pop(context, created?.name ?? name);
              }
            },
    );
  }
}

// --- SITE SEARCH & 1-TAP INLINE CREATE WIDGET ---
class _SiteSearchWidget extends StatefulWidget {
  final String title;
  final String? selectedValue;

  const _SiteSearchWidget({Key? key, required this.title, this.selectedValue}) : super(key: key);

  @override
  State<_SiteSearchWidget> createState() => _SiteSearchWidgetState();
}

class _SiteSearchWidgetState extends State<_SiteSearchWidget> {
  String _query = '';
  bool _isCreating = false;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    List<SiteModel> list = provider.sites;

    if (_query.isNotEmpty) {
      list = list.where((s) => s.name.toLowerCase().contains(_query.toLowerCase())).toList();
    }

    final trimmedQuery = _query.trim();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20,
        left: 16,
        right: 16,
      ),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                )
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search or type site name...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (val) {
                setState(() {
                  _query = val;
                });
              },
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                children: [
                  ...list.map((s) {
                    final selected = s.name == widget.selectedValue;
                    return ListTile(
                      title: Text(s.name, style: TextStyle(fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
                      subtitle: Text(s.location ?? 'Active Site', style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
                      trailing: selected ? const Icon(Icons.check_circle, color: Colors.green) : null,
                      onTap: () => Navigator.pop(context, s.name),
                    );
                  }).toList(),
                  if (trimmedQuery.isNotEmpty) ...[
                    const Divider(height: 20),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.add_location_alt, color: Colors.blue),
                      title: Text('➕ Create Site "$trimmedQuery"', style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 14)),
                      onTap: _isCreating
                          ? null
                          : () async {
                              setState(() {
                                _isCreating = true;
                              });
                              final newSite = SiteModel(id: '', name: trimmedQuery, status: 'active');
                              final created = await provider.createSite(newSite);
                              if (mounted) {
                                Navigator.pop(context, created?.name ?? trimmedQuery);
                              }
                            },
                    ),
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- ASSET SEARCH & 1-TAP INLINE CREATE WIDGET ---
class _AssetSearchWidget extends StatefulWidget {
  final String title;
  final String? selectedValue;

  const _AssetSearchWidget({Key? key, required this.title, this.selectedValue}) : super(key: key);

  @override
  State<_AssetSearchWidget> createState() => _AssetSearchWidgetState();
}

class _AssetSearchWidgetState extends State<_AssetSearchWidget> {
  String _query = '';
  bool _isCreating = false;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    List<AssetModel> list = provider.assets;

    if (_query.isNotEmpty) {
      list = list.where((a) => a.assetName.toLowerCase().contains(_query.toLowerCase())).toList();
    }

    final trimmedQuery = _query.trim();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20,
        left: 16,
        right: 16,
      ),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                )
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search or type machine/tool name...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (val) {
                setState(() {
                  _query = val;
                });
              },
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                children: [
                  ...list.map((a) {
                    final selected = a.assetName == widget.selectedValue;
                    return ListTile(
                      title: Text(a.assetName, style: TextStyle(fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
                      subtitle: Text('Status: ${a.status.toUpperCase()}', style: const TextStyle(fontSize: 11, color: Colors.teal)),
                      trailing: selected ? const Icon(Icons.check_circle, color: Colors.green) : null,
                      onTap: () => Navigator.pop(context, a.assetName),
                    );
                  }).toList(),
                  if (trimmedQuery.isNotEmpty) ...[
                    const Divider(height: 20),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.build_circle, color: Colors.teal),
                      title: Text('➕ Create Asset "$trimmedQuery"', style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold, fontSize: 14)),
                      onTap: _isCreating
                          ? null
                          : () async {
                              setState(() {
                                _isCreating = true;
                              });
                              final newAsset = AssetModel(id: '', assetName: trimmedQuery, status: 'available');
                              final created = await provider.createAsset(newAsset);
                              if (mounted) {
                                Navigator.pop(context, created?.assetName ?? trimmedQuery);
                              }
                            },
                    ),
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- LABOUR SEARCH & 1-TAP INLINE CREATE WIDGET ---
class _LabourSearchWidget extends StatefulWidget {
  final String title;
  final String? selectedValue;

  const _LabourSearchWidget({Key? key, required this.title, this.selectedValue}) : super(key: key);

  @override
  State<_LabourSearchWidget> createState() => _LabourSearchWidgetState();
}

class _LabourSearchWidgetState extends State<_LabourSearchWidget> {
  String _query = '';
  bool _isCreating = false;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    List<LabourModel> list = provider.labourers;

    if (_query.isNotEmpty) {
      list = list.where((l) => l.name.toLowerCase().contains(_query.toLowerCase())).toList();
    }

    final trimmedQuery = _query.trim();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20,
        left: 16,
        right: 16,
      ),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                )
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search or type karigar/labourer name...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (val) {
                setState(() {
                  _query = val;
                });
              },
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                children: [
                  ...list.map((l) {
                    final selected = l.name == widget.selectedValue;
                    return ListTile(
                      title: Text(l.name, style: TextStyle(fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
                      subtitle: Text('Rate: ₹${l.dailyRate.toStringAsFixed(0)}/day • Status: ${l.status.toUpperCase()}', style: const TextStyle(fontSize: 11, color: Colors.purple)),
                      trailing: selected ? const Icon(Icons.check_circle, color: Colors.green) : null,
                      onTap: () => Navigator.pop(context, l.name),
                    );
                  }).toList(),
                  if (trimmedQuery.isNotEmpty) ...[
                    const Divider(height: 20),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.person_add_alt_1, color: Colors.purple),
                      title: Text('➕ Create Labourer "$trimmedQuery"', style: const TextStyle(color: Colors.purple, fontWeight: FontWeight.bold, fontSize: 14)),
                      onTap: _isCreating
                          ? null
                          : () async {
                              setState(() {
                                _isCreating = true;
                              });
                              await provider.createLabourer({
                                'name': trimmedQuery,
                                'daily_rate': 0.0,
                                'status': 'active',
                              });
                              if (mounted) {
                                Navigator.pop(context, trimmedQuery);
                              }
                            },
                    ),
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
