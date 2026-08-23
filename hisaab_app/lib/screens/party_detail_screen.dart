import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/party.dart';
import '../models/entry.dart';
import '../services/api_service.dart';
import '../widgets/entry_card.dart';

class PartyDetailScreen extends StatefulWidget {
  final PartyModel party;
  const PartyDetailScreen({Key? key, required this.party}) : super(key: key);

  @override
  State<PartyDetailScreen> createState() => _PartyDetailScreenState();
}

class _PartyDetailScreenState extends State<PartyDetailScreen> {
  bool _loading = true;
  Map<String, dynamic>? _ledgerData;

  @override
  void initState() {
    super.initState();
    _loadLedger();
  }

  Future<void> _loadLedger() async {
    setState(() => _loading = true);
    final data = await ApiService.fetchPartyLedger(widget.party.id);
    setState(() {
      _ledgerData = data;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text('${widget.party.name} Hisaab', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0.5,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _ledgerData == null
              ? const Center(child: Text('Failed to load ledger'))
              : Column(
                  children: [
                    // Clean Executive Summary Banner (Total In vs Total Out Only)
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF64748B).withOpacity(0.06),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Row(
                        children: [
                          // Total In Section
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD1FAE5),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.south_west_rounded, color: Color(0xFF10B981), size: 22),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('TOTAL IN', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5)),
                                    const SizedBox(height: 2),
                                    Text(
                                      currency.format(_ledgerData!['summary']['total_in'] ?? 0),
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(width: 1, height: 36, color: Colors.grey.shade200),
                          const SizedBox(width: 16),

                          // Total Out Section
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEE2E2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.north_east_rounded, color: Color(0xFFEF4444), size: 22),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('TOTAL OUT', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5)),
                                    const SizedBox(height: 2),
                                    Text(
                                      currency.format(_ledgerData!['summary']['total_out'] ?? 0),
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFEF4444)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: Builder(
                        builder: (context) {
                          List rawList = _ledgerData!['ledger_entries'] ?? [];
                          if (rawList.isEmpty) {
                            return const Center(child: Text('No transaction history for this party.'));
                          }
                          List<EntryModel> entries = rawList.map((e) => EntryModel.fromJson(e)).toList();
                          return ListView.builder(
                            padding: const EdgeInsets.only(bottom: 20),
                            itemCount: entries.length,
                            itemBuilder: (context, index) {
                              return EntryCard(entry: entries[index]);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}
