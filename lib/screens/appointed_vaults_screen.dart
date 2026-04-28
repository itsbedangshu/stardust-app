import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../theme.dart';
import '../services/api_service.dart';
import 'succession_claim_screen.dart';

class AppointedVaultsScreen extends StatefulWidget {
  final VoidCallback onBack;
  final Function(Map<String, dynamic>)? onVaultSelect;

  const AppointedVaultsScreen({super.key, required this.onBack, this.onVaultSelect});

  @override
  State<AppointedVaultsScreen> createState() => _AppointedVaultsScreenState();
}

class _AppointedVaultsScreenState extends State<AppointedVaultsScreen> {
  bool _isLoading = true;
  List<dynamic> _linkedVaults = [];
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
      
      // Separate verified from locked
      final verifiedNomineeIds = vaults.map((v) => v['nominee_id']).toSet();
      final lockedOpps = opps.where((o) => !verifiedNomineeIds.contains(o['nominee_id'])).toList();

      setState(() {
        _linkedVaults = vaults;
        _opportunities = lockedOpps;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading appointed vaults: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        // ── Access Discovery (Link Account cards) ──
                        if (_opportunities.isNotEmpty) ...[
                          ...List.generate(_opportunities.length, (index) {
                            return FadeInUp(
                              duration: const Duration(milliseconds: 400),
                              delay: Duration(milliseconds: 50 * index),
                              child: _linkAccountCard(_opportunities[index]),
                            );
                          }),
                          const SizedBox(height: 24),
                        ],

                        // ── Appointed Vaults section ──
                        if (_linkedVaults.isNotEmpty) ...[
                          FadeInUp(
                            duration: const Duration(milliseconds: 400),
                            child: Row(
                              children: [
                                Icon(Icons.verified_rounded, size: 20, color: AppTheme.primaryBlue),
                                const SizedBox(width: 8),
                                Text(
                                  'Appointed Vaults',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...List.generate(_linkedVaults.length, (index) {
                            return FadeInUp(
                              duration: const Duration(milliseconds: 400),
                              delay: Duration(milliseconds: 100 + 50 * index),
                              child: _appointedVaultTile(_linkedVaults[index]),
                            );
                          }),
                        ],

                        // Empty state
                        if (_opportunities.isEmpty && _linkedVaults.isEmpty)
                          _emptyState(),

                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ── Header matching SS#5 ──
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

  // ── Link Account Card (SS#5 — blue tinted card with link icon + "Link Account" button) ──
  Widget _linkAccountCard(dynamic opportunity) {
    final theme = Theme.of(context);
    final ownerName = opportunity['full_name'] ?? opportunity['owner_name'] ?? 'Vault Owner';
    final relationship = opportunity['relationship'] ?? 'Unknown';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          // Link icon circle
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.link_rounded, color: AppTheme.primaryBlue, size: 22),
          ),
          const SizedBox(width: 14),
          // Name + relationship
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ownerName,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  'Listed as: $relationship',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          // Link Account button
          ElevatedButton(
            onPressed: () => _showUnlockDialog(opportunity),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              elevation: 0,
            ),
            child: const Text(
              'Link Account',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  // ── Appointed Vault Tile (SS#5 — circle avatar, name, relationship, chevron) ──
  Widget _appointedVaultTile(dynamic vault) {
    final theme = Theme.of(context);
    final ownerName = vault['full_name'] ?? vault['owner_name'] ?? 'Vault Owner';
    final relationship = vault['relationship'] ?? 'Unknown';
    final initial = ownerName.isNotEmpty ? ownerName[0].toUpperCase() : 'V';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => widget.onVaultSelect?.call(Map<String, dynamic>.from(vault)),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              // Circle avatar with initial
              CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.12),
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ownerName,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Relationship: $relationship',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                size: 24,
              ),
            ],
          ),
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
            const Text('No vaults found.', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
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
    final ownerName = v['full_name'] ?? v['owner_name'] ?? 'Vault Owner';
    final phoneController = TextEditingController();
    final codeController = TextEditingController();
    final otpController = TextEditingController();
    bool isOtpPhase = false;
    bool isVerifying = false;
    String? otpDestination;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isOtpPhase ? Icons.password_rounded : Icons.lock_rounded,
                    color: AppTheme.primaryBlue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isOtpPhase ? 'OTP Verification' : 'Unlock Vault',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isOtpPhase) ...[
                    Text(
                      'To securely access $ownerName\'s vault, please provide the owner\'s registered mobile number and the 9-character security code.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Owner\'s Phone Number',
                        hintText: '+91 XXXXXXXXXX',
                        prefixIcon: const Icon(Icons.phone_rounded),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: codeController,
                      decoration: InputDecoration(
                        labelText: 'Security Code',
                        hintText: 'ABC-DEF-GHI',
                        prefixIcon: const Icon(Icons.security_rounded),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      textCapitalization: TextCapitalization.characters,
                    ),
                  ] else ...[
                    Text(
                      'A verification pulse has been transmitted to $ownerName\'s phone ($otpDestination). Please enter the 6-digit code to finalize access.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: otpController,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 6,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 8),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: '000000',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        filled: true,
                        fillColor: AppTheme.snowGrey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isVerifying ? null : () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: isVerifying ? null : () async {
                  setDialogState(() => isVerifying = true);
                  try {
                    if (!isOtpPhase) {
                      // Phase 1: Initiate
                      final res = await _api.initiateVaultVerification(
                        nomineeId: v['nominee_id'],
                        ownerPhone: phoneController.text.trim(),
                        securityCode: codeController.text.trim(),
                      );

                      if (res['success'] == true) {
                        setDialogState(() {
                          isOtpPhase = true;
                          isVerifying = false;
                          otpDestination = res['destinationSnippet'] ?? 'registered phone';
                        });
                      } else {
                        throw res['message'] ?? 'Verification failed';
                      }
                    } else {
                      // Phase 2: Verify OTP
                      final res = await _api.verifyVaultOTP(
                        nomineeId: v['nominee_id'],
                        otp: otpController.text.trim(),
                      );

                      if (res['success'] == true) {
                        Navigator.pop(context);
                        _showAccessGrantedDialog();
                        _loadAll();
                      } else {
                        throw res['message'] ?? 'Invalid OTP';
                      }
                    }
                  } catch (e) {
                    setDialogState(() => isVerifying = false);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString()), backgroundColor: Colors.redAccent),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: isVerifying
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(
                        isOtpPhase ? 'Finalize Access' : 'Send Pulse',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Access Granted Dialog (SS#9) ──
  void _showAccessGrantedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 24),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Access Granted',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Your identity has been verified successfully!',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),
            // Instructions card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.snowGrey,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _instructionStep('1', 'Open the sidebar menu (≡)'),
                  const SizedBox(height: 12),
                  _instructionStep('2', 'Tap the account switcher dropdown at the top'),
                  const SizedBox(height: 12),
                  _instructionStep('3', 'Select the inherited vault to view its contents'),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text('Got It', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _instructionStep(String number, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22, height: 22,
          decoration: BoxDecoration(
            color: AppTheme.primaryBlue.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: AppTheme.primaryBlue,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, height: 1.4),
          ),
        ),
      ],
    );
  }
}
