import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/entry_card.dart';
import 'entries_screen.dart';
import 'add_entry_screen.dart';
import 'parties_screen.dart';
import 'sites_screen.dart';
import 'assets_screen.dart';
import 'labour_screen.dart';
import 'ai_query_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<AppProvider>(context, listen: false).refreshAllData());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Light Slate Background
      appBar: AppBar(
        title: const Text(
          'Hisaab Business Ledger',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF4F46E5)),
            onPressed: () => Provider.of<AppProvider>(context, listen: false).refreshAllData(),
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.entries.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final pendingEntries = provider.pendingEntries;

          return RefreshIndicator(
            onRefresh: provider.refreshAllData,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Featured Action Hero Card: BUSINESS ENTRIES (Tapping Card -> View All Entries, Button -> Add New)
                  _buildFeaturedModuleCard(
                    context,
                    title: 'Business Entries & Ledger',
                    subtitle: 'Tap to view all ledger entries, income & expenses',
                    icon: Icons.receipt_long_rounded,
                    accentColor: const Color(0xFF4F46E5),
                    bgColor: const Color(0xFFEEF2FF),
                    onCardTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EntriesScreen())),
                    onAddTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEntryScreen())),
                  ),
                  const SizedBox(height: 14),

                  // 2. Module Grid (2 Columns)
                  Row(
                    children: [
                      Expanded(
                        child: _buildStandardModuleCard(
                          context,
                          title: 'Parties Directory',
                          subtitle: 'Customers, Suppliers & Labour',
                          icon: Icons.people_alt_rounded,
                          accentColor: const Color(0xFF0D9488), // Teal
                          bgColor: const Color(0xFFCCFBF1),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PartiesScreen())),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStandardModuleCard(
                          context,
                          title: 'Sites & Projects',
                          subtitle: 'Construction & Work Sites',
                          icon: Icons.location_city_rounded,
                          accentColor: const Color(0xFFD97706), // Amber
                          bgColor: const Color(0xFFFEF3C7),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SitesScreen())),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _buildStandardModuleCard(
                          context,
                          title: 'Labour & Attendance',
                          subtitle: 'Daily Attendance & Upaad Tally',
                          icon: Icons.engineering_rounded,
                          accentColor: const Color(0xFF7C3AED), // Violet / Purple
                          bgColor: const Color(0xFFF3E8FF),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LabourScreen())),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStandardModuleCard(
                          context,
                          title: 'Asset Lending',
                          subtitle: 'Track Equipment Loan Status',
                          icon: Icons.handyman_rounded,
                          accentColor: const Color(0xFF0EA5E9), // Ocean Blue
                          bgColor: const Color(0xFFE0F2FE),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AssetsScreen())),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // AI Ask Banner Module Card
                  InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AIQueryScreen())),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7C3AED), Color(0xFFC084FC)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.purple.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.psychology_rounded, color: Colors.white, size: 26),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ask Hisaab AI Assistant',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                                ),
                                Text(
                                  'Ask questions like "How much was spent on Site A?"',
                                  style: TextStyle(fontSize: 12, color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 3. Pending Action Items / Mini To-Do System Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.pending_actions_rounded, color: Color(0xFFD97706), size: 20),
                          const SizedBox(width: 6),
                          const Text(
                            'Pending Approvals & To-Do',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: pendingEntries.isNotEmpty ? const Color(0xFFFEF3C7) : const Color(0xFFE2E8F0),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${pendingEntries.length}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: pendingEntries.isNotEmpty ? const Color(0xFF92400E) : const Color(0xFF475569),
                              ),
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EntriesScreen())),
                        child: const Text('View All Entries', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),

                  // Pending Entries To-Do Cards List
                  if (pendingEntries.isEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded, color: Color(0xFF059669), size: 36),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'All Clear! No Pending Tasks',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF065F46)),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'All entries have been reviewed & confirmed.',
                                  style: TextStyle(fontSize: 12, color: Color(0xFF047857)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: pendingEntries.length,
                      itemBuilder: (context, index) {
                        final entry = pendingEntries[index];
                        return EntryCard(
                          entry: entry,
                          onApprove: () async {
                            bool ok = await provider.approveEntry(entry.id);
                            if (ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Entry approved & posted!'), backgroundColor: Colors.green),
                              );
                            }
                          },
                          onReject: () async {
                            bool ok = await provider.rejectEntry(entry.id);
                            if (ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Entry rejected!'), backgroundColor: Colors.red),
                              );
                            }
                          },
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const EntriesScreen()),
                            );
                          },
                        );
                      },
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Featured Hero Card Component (Entries Module: Tapping Card -> View All, Button -> Add New Entry)
  Widget _buildFeaturedModuleCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required Color bgColor,
    required VoidCallback onCardTap,
    required VoidCallback onAddTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accentColor.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onCardTap, // Tapping card opens EntriesScreen!
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
                      child: Icon(icon, color: accentColor, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A))),
                          Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onAddTap, // Button directly opens AddEntryScreen!
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text('Add New Entry', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Standard Module Card Component
  Widget _buildStandardModuleCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF64748B).withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(10)),
                  child: Icon(icon, color: accentColor, size: 20),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
