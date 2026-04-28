import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui';
import '../theme.dart';
import '../services/api_service.dart';
import 'succession_claim_screen.dart';

class AppointedVaultsScreen extends StatefulWidget {
  final VoidCallback onBack;

  const AppointedVaultsScreen({super.key, required this.onBack});

  @override
  State<AppointedVaultsScreen> createState() => _AppointedVaultsScreenState();
}

class _AppointedVaultsScreenState extends State<AppointedVaultsScreen> {
  bool _isLoading = true;
  List<dynamic> _vaults = [];
  List<dynamic> _opportunities = [];
  final ApiService _api = ApiService();

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _isLoading = true);
    try {
      final vaults = await _api.getInheritedAccounts();
      final opps = await _api.getNomineeOpportunities();
      setState(() {
        _vaults = vaults;
        _opportunities = opps;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading appointed vaults: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final combinedVaults = [..._vaults, ..._opportunities];
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(context),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadAll,
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        _sectionTitle('Appointed Vaults', Icons.verified_user_rounded),
                        const SizedBox(height: 12),
                        if (combinedVaults.isEmpty)
                          _emptyState()
                        else
                          ...combinedVaults.map((v) => _vaultCard(v)),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 10),
      child: Row(
        children: [
          IconButton(
            onPressed: widget.onBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            'Appointed Vaults',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryBlue),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
      ],
    );
  }

  Widget _vaultCard(dynamic v) {
    final theme = Theme.of(context);
    final ownerName = v['full_name'] ?? v['owner_name'] ?? 'Vault Owner';
    final relationship = v['relationship'] ?? 'Unknown';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
      ),
      child: InkWell(
        onTap: () => _showUnlockDialog(v),
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _profileImage(ownerName),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.lock_rounded, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text('Locked Vault', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(ownerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('Listed as: $relationship', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.lock_outline_rounded, size: 20, color: Colors.grey),
            ],
          ),
        ),
      ),
    ).animate().fadeIn().scale();
  }

  Widget _profileImage(String? name) {
    return Container(
      width: 48, height: 48,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppTheme.primaryBlue, AppTheme.primaryBlue.withValues(alpha: 0.6)]),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          (name ?? 'U').substring(0, 1).toUpperCase(),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Icon(Icons.verified_user_outlined, size: 64, color: Colors.grey.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            const Text('No vaults found.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            const Text(
              'Once you are appointed as a nominee and link\nthe account, it will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  void _showUnlockDialog(dynamic v) {
    final codeController = TextEditingController();
    final ownerName = v['full_name'] ?? v['owner_name'] ?? 'Vault Owner';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.lock_rounded, color: AppTheme.primaryBlue),
            const SizedBox(width: 8),
            const Text('Unlock Vault'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('To securely access $ownerName\'s vault, please enter the 9-character security code provided to you by the owner.'),
            const SizedBox(height: 20),
            TextField(
              controller: codeController,
              decoration: const InputDecoration(
                labelText: 'Security Code',
                hintText: 'XXX-XXX-XXX',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.security_rounded),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              try {
                final res = await _api.linkNomineeAccount(v['nominee_id'], codeController.text);
                if (res['success']) {
                  Navigator.pop(context);
                  _openClaimScreen(v);
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Verification Failed: $e')));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Verify & Unlock'),
          ),
        ],
      ),
    );
  }

  void _openClaimScreen(dynamic v) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SuccessionClaimScreen(vault: v)),
    ).then((_) => _loadAll());
  }
}
