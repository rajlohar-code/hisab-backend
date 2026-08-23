import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/entry.dart';
import '../models/party.dart';
import '../models/asset.dart';
import '../models/site.dart';

class ApiService {
  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'bypass-tunnel-reminder': 'true',
    'Bypass-Tunnel-Reminder': 'true',
    'User-Agent': 'HisaabFlutterApp',
  };

  // Fetch entries (optionally filtered by status, party, site)
  static Future<List<EntryModel>> fetchEntries({String? status, String? partyName, String? siteName}) async {
    try {
      Uri uri = Uri.parse(ApiConfig.entries).replace(queryParameters: {
        if (status != null && status.isNotEmpty) 'status': status,
        if (partyName != null && partyName.isNotEmpty) 'party_name': partyName,
        if (siteName != null && siteName.isNotEmpty) 'site_name': siteName,
      });

      final response = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        List data = json.decode(response.body);
        return data.map((item) => EntryModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching entries: $e');
      return [];
    }
  }

  // Create entry
  static Future<bool> createEntry(EntryModel entry) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.entries),
        headers: _headers,
        body: json.encode(entry.toJson()),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      print('Error creating entry: $e');
      return false;
    }
  }

  // Update entry
  static Future<bool> updateEntry(String entryId, EntryModel entry) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.entries}/$entryId'),
        headers: _headers,
        body: json.encode(entry.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating entry: $e');
      return false;
    }
  }

  // Approve pending entry
  static Future<bool> approveEntry(String entryId) async {
    try {
      final response = await http.patch(Uri.parse('${ApiConfig.entries}/$entryId/approve'), headers: _headers);
      return response.statusCode == 200;
    } catch (e) {
      print('Error approving entry: $e');
      return false;
    }
  }

  // Reject pending entry
  static Future<bool> rejectEntry(String entryId) async {
    try {
      final response = await http.patch(Uri.parse('${ApiConfig.entries}/$entryId/reject'), headers: _headers);
      return response.statusCode == 200;
    } catch (e) {
      print('Error rejecting entry: $e');
      return false;
    }
  }

  // Delete entry
  static Future<bool> deleteEntry(String entryId) async {
    try {
      final response = await http.delete(Uri.parse('${ApiConfig.entries}/$entryId'), headers: _headers);
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting entry: $e');
      return false;
    }
  }

  // Fetch Parties
  static Future<List<PartyModel>> fetchParties() async {
    try {
      final response = await http.get(Uri.parse(ApiConfig.parties), headers: _headers).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        List data = json.decode(response.body);
        return data.map((item) => PartyModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching parties: $e');
      return [];
    }
  }

  // Create Party (returns PartyModel if created)
  static Future<PartyModel?> createParty(PartyModel party) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.parties),
        headers: _headers,
        body: json.encode(party.toJson()),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return PartyModel.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      print('Error creating party: $e');
      return null;
    }
  }

  // Update Party
  static Future<bool> updateParty(String partyId, PartyModel party) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.parties}/$partyId'),
        headers: _headers,
        body: json.encode(party.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating party: $e');
      return false;
    }
  }

  // Delete Party
  static Future<bool> deleteParty(String partyId) async {
    try {
      final response = await http.delete(Uri.parse('${ApiConfig.parties}/$partyId'), headers: _headers);
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting party: $e');
      return false;
    }
  }

  // Fetch Party Ledger
  static Future<Map<String, dynamic>?> fetchPartyLedger(String partyId) async {
    try {
      final response = await http.get(Uri.parse('${ApiConfig.parties}/$partyId'), headers: _headers);
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      print('Error fetching party ledger: $e');
      return null;
    }
  }

  // Fetch Assets
  static Future<List<AssetModel>> fetchAssets() async {
    try {
      final response = await http.get(Uri.parse(ApiConfig.assets), headers: _headers).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        List data = json.decode(response.body);
        return data.map((item) => AssetModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching assets: $e');
      return [];
    }
  }

  // Create Asset
  static Future<AssetModel?> createAsset(AssetModel asset) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.assets),
        headers: _headers,
        body: json.encode(asset.toJson()),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return AssetModel.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      print('Error creating asset: $e');
      return null;
    }
  }

  // Update Asset
  static Future<bool> updateAsset(String assetId, AssetModel asset) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.assets}/$assetId'),
        headers: _headers,
        body: json.encode(asset.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating asset: $e');
      return false;
    }
  }

  // Delete Asset
  static Future<bool> deleteAsset(String assetId) async {
    try {
      final response = await http.delete(Uri.parse('${ApiConfig.assets}/$assetId'), headers: _headers);
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting asset: $e');
      return false;
    }
  }

  // Fetch Sites
  static Future<List<SiteModel>> fetchSites() async {
    try {
      final response = await http.get(Uri.parse(ApiConfig.sites), headers: _headers).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        List data = json.decode(response.body);
        return data.map((item) => SiteModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching sites: $e');
      return [];
    }
  }

  // Create Site
  static Future<SiteModel?> createSite(SiteModel site) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.sites),
        headers: _headers,
        body: json.encode(site.toJson()),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return SiteModel.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      print('Error creating site: $e');
      return null;
    }
  }

  // Update Site
  static Future<bool> updateSite(String siteId, SiteModel site) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.sites}/$siteId'),
        headers: _headers,
        body: json.encode(site.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating site: $e');
      return false;
    }
  }

  // Delete Site
  static Future<bool> deleteSite(String siteId) async {
    try {
      final response = await http.delete(Uri.parse('${ApiConfig.sites}/$siteId'), headers: _headers);
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting site: $e');
      return false;
    }
  }

  // Fetch Summary Report
  static Future<Map<String, dynamic>> fetchSummaryReport({String? siteName}) async {
    try {
      Uri uri = Uri.parse('${ApiConfig.reports}/summary').replace(queryParameters: {
        if (siteName != null && siteName.isNotEmpty) 'site_name': siteName,
      });
      final response = await http.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return {};
    } catch (e) {
      print('Error fetching summary report: $e');
      return {};
    }
  }

  // Fetch Labourers
  static Future<List<dynamic>> fetchLabourers({String? status}) async {
    try {
      Uri uri = Uri.parse(ApiConfig.labour).replace(queryParameters: {
        if (status != null && status.isNotEmpty) 'status': status,
      });
      final response = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        Map data = json.decode(response.body);
        return data['data'] ?? [];
      }
      return [];
    } catch (e) {
      print('Error fetching labourers: $e');
      return [];
    }
  }

  // Create Labourer
  static Future<bool> createLabourer(Map<String, dynamic> labourData) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.labour),
        headers: _headers,
        body: json.encode(labourData),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error creating labourer: $e');
      return false;
    }
  }

  // Update Labourer
  static Future<bool> updateLabourer(String labourId, Map<String, dynamic> labourData) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.labour}/$labourId'),
        headers: _headers,
        body: json.encode(labourData),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating labourer: $e');
      return false;
    }
  }

  // Delete Labourer
  static Future<bool> deleteLabourer(String labourId) async {
    try {
      final response = await http.delete(Uri.parse('${ApiConfig.labour}/$labourId'), headers: _headers);
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting labourer: $e');
      return false;
    }
  }

  // Fetch Daily Attendance
  static Future<List<dynamic>> fetchAttendance({String? dateStr}) async {
    try {
      Uri uri = Uri.parse('${ApiConfig.labour}/attendance').replace(queryParameters: {
        if (dateStr != null && dateStr.isNotEmpty) 'date_str': dateStr,
      });
      final response = await http.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        Map data = json.decode(response.body);
        return data['data'] ?? [];
      }
      return [];
    } catch (e) {
      print('Error fetching attendance: $e');
      return [];
    }
  }

  // Mark 1-Tap Attendance
  static Future<bool> markAttendance(Map<String, dynamic> attData) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.labour}/attendance'),
        headers: _headers,
        body: json.encode(attData),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error marking attendance: $e');
      return false;
    }
  }

  // Fetch Labour Summary (Earned vs Upaad vs Balance)
  static Future<Map<String, dynamic>?> fetchLabourSummary(String labourId) async {
    try {
      final response = await http.get(Uri.parse('${ApiConfig.labour}/$labourId/summary'), headers: _headers);
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      print('Error fetching labour summary: $e');
      return null;
    }
  }

  // Ask AI Natural Query
  static Future<String> askAI(String question) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.aiQuery),
        headers: _headers,
        body: json.encode({'question': question}),
      );
      if (response.statusCode == 200) {
        Map data = json.decode(response.body);
        return data['answer'] ?? 'No response received.';
      }
      return 'API Error (${response.statusCode})';
    } catch (e) {
      return 'Connection error: $e';
    }
  }
}
