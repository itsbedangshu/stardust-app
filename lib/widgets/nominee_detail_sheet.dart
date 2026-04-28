import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../theme.dart';
import '../services/nominee_service.dart';

class NomineeDetailSheet extends StatefulWidget {
  final Map<String, dynamic> nominee;
  final VoidCallback onRemoved;
  final VoidCallback onVerified;

  const NomineeDetailSheet({
    super.key,
    required this.nominee,
    required this.onRemoved,
    required this.onVerified,
  });

  @override
  State<NomineeDetailSheet> createState() => _NomineeDetailSheetState();
}

class _NomineeDetailSheetState extends State<NomineeDetailSheet> {
  final NomineeService _nomineeService = NomineeService();
  final _otpController = TextEditingController();
  bool _isVerifying = false;
  bool _isRemoving = false;
  bool _otpSent = false;
  String? _errorMessage;

  bool get _isVerified =>
      widget.nominee['is_verified'] == 1 ||
      widget.nominee['is_verified'] == true;

  String get _name => widget.nominee['full_name'] ?? 'Unknown';
  String get _relationship => widget.nominee['relationship'] ?? 'Family';
  String get _mobile => widget.nominee['mobile'] ?? '';
  String get _email => widget.nominee['email'] ?? '';
  String get _initial => _name.isNotEmpty ? _name[0].toUpperCase() : 'N';

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOTP() async {
    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });
    try {
      // Send phone OTP if mobile exists
      if (_mobile.isNotEmpty) {
        await _nomineeService.sendNomineePhoneOTP(_mobile);
      }
      setState(() {
        _otpSent = true;
        _isVerifying = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isVerifying = false;
      });
    }
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.trim().length < 4) return;

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });
    try {
      await _nomineeService.verifyNomineePhoneOTP(_otpController.text.trim());
      if (mounted) {
        widget.onVerified();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Nominee verified successfully!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isVerifying = false;
      });
    }
  }

  Future<void> _removeNominee() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove Nominee?'),
        content: Text('Are you sure you want to remove $_name from your vault? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isRemoving = true);
    try {
      // Call API to remove nominee and callback
      widget.onRemoved();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to remove: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isRemoving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 12, bottom: 32),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 28),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Avatar
            FadeInDown(
              duration: const Duration(milliseconds: 400),
              child: CircleAvatar(
                radius: 44,
                backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
                child: Text(
                  _initial,
                  style: const TextStyle(
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 32,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Name
            FadeInDown(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 50),
              child: Text(
                _name,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 4),

            // Relationship
            FadeInDown(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 100),
              child: Text(
                _relationship,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Contact info row
            FadeInDown(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 150),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_mobile.isNotEmpty) ...[
                    Icon(Icons.phone_android_rounded, size: 14, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                    const SizedBox(width: 4),
                    Text(
                      _mobile.startsWith('+') ? _mobile : '+91$_mobile',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                  if (_mobile.isNotEmpty && _email.isNotEmpty)
                    const SizedBox(width: 16),
                  if (_email.isNotEmpty) ...[
                    Icon(Icons.mail_outline_rounded, size: 14, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        _email,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Status section
            if (_isVerified)
              _verifiedBadge()
            else
              _verificationSection(),

            const SizedBox(height: 24),
            Divider(color: theme.colorScheme.outline.withValues(alpha: 0.3)),
            const SizedBox(height: 16),

            // Remove action
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              child: GestureDetector(
                onTap: _isRemoving ? null : _removeNominee,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.person_remove_rounded, color: Colors.red.shade400, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Remove Nominee from Vault',
                      style: TextStyle(
                        color: Colors.red.shade400,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _verifiedBadge() {
    return FadeInUp(
      duration: const Duration(milliseconds: 400),
      delay: const Duration(milliseconds: 200),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.verified_rounded, color: Colors.green.shade600, size: 20),
            const SizedBox(width: 8),
            Text(
              'Fully Verified Nominee',
              style: TextStyle(
                color: Colors.green.shade600,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _verificationSection() {
    final theme = Theme.of(context);

    return FadeInUp(
      duration: const Duration(milliseconds: 400),
      delay: const Duration(milliseconds: 200),
      child: Column(
        children: [
          // Section header
          Text(
            'Account Verification',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),

          // Info banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: AppTheme.primaryBlue.withValues(alpha: 0.7), size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Verification code sent to your phone number and email address.',
                    style: TextStyle(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.8),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // OTP Input
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.snowGrey,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.mist),
            ),
            child: TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: TextStyle(
                letterSpacing: 12,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              maxLength: 6,
              decoration: InputDecoration(
                border: InputBorder.none,
                counterText: '',
                hintText: '0 0 0 0 0 0',
                hintStyle: TextStyle(
                  letterSpacing: 12,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                ),
              ),
            ),
          ),

          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ],
          const SizedBox(height: 20),

          // Verify Button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _isVerifying ? null : (_otpSent ? _verifyOTP : _sendOTP),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: _isVerifying
                  ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : Text(
                      _otpSent ? 'Verify & Confirm' : 'Send Verification Code',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
            ),
          ),
          const SizedBox(height: 12),

          // Cancel
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel & Go Back',
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
