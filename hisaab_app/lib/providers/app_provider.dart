import 'package:flutter/foundation.dart';
import '../models/entry.dart';
import '../models/party.dart';
import '../models/asset.dart';
import '../models/site.dart';
import '../services/api_service.dart';

import '../models/labour.dart';

class AppProvider with ChangeNotifier {
  List<EntryModel> _allEntries = [];
  List<EntryModel> _pendingEntries = [];
  List<EntryModel> _approvedEntries = [];
  List<PartyModel> _parties = [];
  List<LabourModel> _labourers = [];
  List<SiteModel> _sites = [];
  List<AssetModel> _assets = [];
  Map<String, dynamic> _summary = {};
  bool _isLoading = false;

  List<EntryModel> get entries => _allEntries.isNotEmpty ? _allEntries : [..._pendingEntries, ..._approvedEntries];
  List<EntryModel> get pendingEntries => _pendingEntries;
  List<EntryModel> get approvedEntries => _approvedEntries;
  List<PartyModel> get parties => _parties;
  List<LabourModel> get labourers => _labourers;
  List<SiteModel> get sites => _sites;
  List<AssetModel> get assets => _assets;
  Map<String, dynamic> get summary => _summary;
  bool get isLoading => _isLoading;
  int get pendingCount => _pendingEntries.length;

  // Ultra-fast Parallel Concurrent Data Loading
  Future<void> refreshAllData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final rawLabourers = await ApiService.fetchLabourers();
      final results = await Future.wait([
        ApiService.fetchEntries(status: 'pending'),
        ApiService.fetchEntries(status: 'approved'),
        ApiService.fetchParties(),
        ApiService.fetchSites(),
        ApiService.fetchAssets(),
        ApiService.fetchSummaryReport(),
        ApiService.fetchEntries(), // All entries (pending, approved, rejected)
      ]);

      _pendingEntries = results[0] as List<EntryModel>;
      _approvedEntries = results[1] as List<EntryModel>;
      _parties = (results[2] as List<PartyModel>).where((p) => p.type.toLowerCase() != 'labour').toList();
      _labourers = rawLabourers.map((item) => LabourModel.fromJson(item)).toList();
      _sites = results[3] as List<SiteModel>;
      _assets = results[4] as List<AssetModel>;
      _summary = results[5] as Map<String, dynamic>;
      _allEntries = results[6] as List<EntryModel>;
    } catch (e) {
      print('Refresh error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- ENTRIES CRUD ---
  Future<bool> approveEntry(String entryId) async {
    bool success = await ApiService.approveEntry(entryId);
    if (success) await refreshAllData();
    return success;
  }

  Future<bool> rejectEntry(String entryId) async {
    bool success = await ApiService.rejectEntry(entryId);
    if (success) await refreshAllData();
    return success;
  }

  Future<bool> addEntry(EntryModel entry) async {
    bool success = await ApiService.createEntry(entry);
    if (success) await refreshAllData();
    return success;
  }

  Future<bool> updateEntry(String entryId, EntryModel entry) async {
    bool success = await ApiService.updateEntry(entryId, entry);
    if (success) await refreshAllData();
    return success;
  }

  Future<bool> deleteEntry(String entryId) async {
    bool success = await ApiService.deleteEntry(entryId);
    if (success) await refreshAllData();
    return success;
  }

  // --- PARTIES CRUD & INLINE CREATION ---
  Future<PartyModel?> createParty(PartyModel party) async {
    final created = await ApiService.createParty(party);
    if (created != null) {
      _parties.add(created);
      notifyListeners();
    }
    return created;
  }

  Future<bool> updateParty(String partyId, PartyModel party) async {
    bool success = await ApiService.updateParty(partyId, party);
    if (success) await refreshAllData();
    return success;
  }

  Future<bool> deleteParty(String partyId) async {
    bool success = await ApiService.deleteParty(partyId);
    if (success) await refreshAllData();
    return success;
  }

  // --- SITES CRUD & INLINE CREATION ---
  Future<SiteModel?> createSite(SiteModel site) async {
    final created = await ApiService.createSite(site);
    if (created != null) {
      _sites.add(created);
      notifyListeners();
    }
    return created;
  }

  Future<bool> updateSite(String siteId, SiteModel site) async {
    bool success = await ApiService.updateSite(siteId, site);
    if (success) await refreshAllData();
    return success;
  }

  Future<bool> deleteSite(String siteId) async {
    bool success = await ApiService.deleteSite(siteId);
    if (success) await refreshAllData();
    return success;
  }

  // --- ASSETS CRUD & INLINE CREATION ---
  Future<AssetModel?> createAsset(AssetModel asset) async {
    final created = await ApiService.createAsset(asset);
    if (created != null) {
      _assets.add(created);
      notifyListeners();
    }
    return created;
  }

  Future<bool> updateAsset(String assetId, AssetModel asset) async {
    bool success = await ApiService.updateAsset(assetId, asset);
    if (success) await refreshAllData();
    return success;
  }

  Future<bool> deleteAsset(String assetId) async {
    bool success = await ApiService.deleteAsset(assetId);
    if (success) await refreshAllData();
    return success;
  }

  // --- LABOUR CRUD ---
  Future<bool> createLabourer(Map<String, dynamic> data) async {
    bool ok = await ApiService.createLabourer(data);
    if (ok) await refreshAllData();
    return ok;
  }

  Future<bool> updateLabourer(String labourId, Map<String, dynamic> data) async {
    bool ok = await ApiService.updateLabourer(labourId, data);
    if (ok) await refreshAllData();
    return ok;
  }

  Future<bool> deleteLabourer(String labourId) async {
    bool ok = await ApiService.deleteLabourer(labourId);
    if (ok) await refreshAllData();
    return ok;
  }
}
