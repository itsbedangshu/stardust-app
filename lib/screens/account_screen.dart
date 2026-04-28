import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme.dart';
import '../services/auth_service.dart';
import '../widgets/stardust_background.dart';
import '../widgets/glass_card.dart';

class AccountScreen extends StatefulWidget {
  final VoidCallback onBack;
  final bool isReadOnly;

  const AccountScreen({super.key, required this.onBack, this.isReadOnly = false});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final AuthService _auth = AuthService();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = true;
  bool _isSaving = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  bool _isEmailVerified = false;
  bool _isVerifyingEmail = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final profile = await _auth.getProfile();
      setState(() {
        _nameController.text = profile['full_name'] ?? '';
        _emailController.text = profile['email'] ?? '';
        _mobileController.text = profile['mobile'] ?? '';
        _addressController.text = profile['address'] ?? '';
        _genderController.text = profile['gender'] ?? '';
        _dobController.text = profile['dob'] ?? '';
        _isEmailVerified = profile['is_email_verified'] == true || profile['is_email_verified'] == 1;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading profile: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await _auth.updateProfile({
        'full_name': _nameController.text,
        'email': _emailController.text,
        'mobile': _mobileController.text,
        'address': _addressController.text,
        'gender': _genderController.text,
        'dob': _dobController.text,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account profile updated successfully.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update: $e')),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _startEmailVerification() async {
    setState(() => _isVerifyingEmail = true);
    try {
      await _auth.sendEmailOtp();
      if (!mounted) return;
      _showOtpDialog();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send OTP: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      setState(() => _isVerifyingEmail = false);
    }
  }

  void _showOtpDialog() {
    final otpController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Verify Email'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter the 6-digit code sent to your email.'),
            const SizedBox(height: 16),
            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                hintText: '000000',
                counterText: '',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              try {
                await _auth.verifyEmailOtp(otpController.text.trim());
                if (!mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Email verified successfully!'), backgroundColor: Colors.green),
                );
                _loadProfile();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Verification failed: $e'), backgroundColor: Colors.redAccent),
                );
              }
            },
            child: const Text('Verify'),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionScore() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _auth.getProfileCompletion(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox(height: 40);
        final score = snapshot.data!['score'] ?? 0;
        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Dossier Completeness', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Text('$score%', style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.primaryBlue)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: score / 100,
                      minHeight: 6,
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      valueColor: const AlwaysStoppedAnimation(AppTheme.primaryBlue),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobController.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  void _selectGender() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text('Select Gender', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ),
            ListTile(
              leading: const Icon(Icons.male_rounded),
              title: const Text('Male'),
              onTap: () { setState(() => _genderController.text = 'Male'); Navigator.pop(context); },
            ),
            ListTile(
              leading: const Icon(Icons.female_rounded),
              title: const Text('Female'),
              onTap: () { setState(() => _genderController.text = 'Female'); Navigator.pop(context); },
            ),
            ListTile(
              leading: const Icon(Icons.transgender_rounded),
              title: const Text('Other'),
              onTap: () { setState(() => _genderController.text = 'Other'); Navigator.pop(context); },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StardustBackground(
        child: Column(
          children: [
            _header(context),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _profileAvatar(),
                            const SizedBox(height: 32),
                            _sectionTitle('Personal Identity', Icons.person_rounded),
                            const SizedBox(height: 16),
                            GlassCard(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  children: [
                                    _buildTextField(
                                      controller: _nameController,
                                      label: 'Full Name',
                                      icon: Icons.badge_rounded,
                                      validator: (v) => v!.isEmpty ? 'Name is required' : null,
                                    ),
                                    const SizedBox(height: 16),
                                    _buildTextField(
                                      controller: _genderController,
                                      label: 'Gender',
                                      icon: Icons.wc_rounded,
                                    ),
                                    const SizedBox(height: 16),
                                    _buildTextField(
                                      controller: _dobController,
                                      label: 'Date of Birth (YYYY-MM-DD)',
                                      icon: Icons.calendar_today_rounded,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            _sectionTitle('Contact Protocols', Icons.contact_mail_rounded),
                            const SizedBox(height: 16),
                            // Dossier Completion Score
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: _buildCompletionScore(),
                            ),
                            const SizedBox(height: 24),

                            GlassCard(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  children: [
                                    _buildTextField(
                                      controller: _emailController,
                                      label: 'Email Pulse',
                                      icon: Icons.alternate_email_rounded,
                                      enabled: false,
                                      suffix: _isEmailVerified 
                                        ? const Icon(Icons.verified_rounded, color: Colors.green, size: 20)
                                        : TextButton(
                                            onPressed: _isVerifyingEmail ? null : _startEmailVerification,
                                            child: const Text('Verify Now', style: TextStyle(fontSize: 12)),
                                          ),
                                    ),
                                    const SizedBox(height: 16),
                                    _buildTextField(
                                      controller: _mobileController,
                                      label: 'Mobile Link',
                                      icon: Icons.phone_android_rounded,
                                      enabled: false,
                                    ),
                                    const SizedBox(height: 16),
                                    _buildTextField(
                                      controller: _addressController,
                                      label: 'Physical Address',
                                      icon: Icons.location_on_rounded,
                                      maxLines: 3,
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildTextField(
                                            controller: _genderController,
                                            label: 'Gender',
                                            icon: Icons.person_outline_rounded,
                                            enabled: false,
                                            onTap: _selectGender,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _buildTextField(
                                            controller: _dobController,
                                            label: 'DOB',
                                            icon: Icons.calendar_today_rounded,
                                            enabled: false,
                                            onTap: _selectDate,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 40),
                            if (!widget.isReadOnly)
                              SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: ElevatedButton(
                                    onPressed: _isSaving ? null : _saveProfile,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.primaryBlue,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      elevation: 8,
                                      shadowColor: AppTheme.primaryBlue.withValues(alpha: 0.5),
                                    ),
                                    child: _isSaving
                                        ? const CircularProgressIndicator(color: Colors.white)
                                        : const Text(
                                            'Synchronize Profile',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                  ),
                                )
                            else
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.lock_outline_rounded, color: AppTheme.primaryBlue, size: 20),
                                    const SizedBox(width: 12),
                                    const Text(
                                      'Profile locked in view-only mode',
                                      style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(duration: 400.ms),
              ),
            ],
          ),
        ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 20,
        left: 20,
        right: 20,
        bottom: 20,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: widget.onBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          const Text(
            'Account Dossier',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileAvatar() {
    final firstLetter = _nameController.text.isNotEmpty
        ? _nameController.text[0].toUpperCase()
        : 'U';

    return Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.5), width: 2),
            ),
            child: CircleAvatar(
              radius: 50,
              backgroundColor: AppTheme.primaryBlue,
              child: Text(
                firstLetter,
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _nameController.text.isEmpty ? 'New Citizen' : _nameController.text,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const Text(
            'Stardust Bio-Identity Verified',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.primaryBlue,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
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
        Text(
          title.toUpperCase(),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    bool enabled = true,
    int maxLines = 1,
    Widget? suffix,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.6), fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: TextFormField(
            controller: controller,
            enabled: enabled && onTap == null,
            readOnly: onTap != null,
            maxLines: maxLines,
            style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 16),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppTheme.primaryBlue, size: 20),
              suffixIcon: suffix,
              filled: true,
              fillColor: theme.colorScheme.surface.withValues(alpha: 0.5),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: theme.colorScheme.outline.withValues(alpha: 0.1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: theme.colorScheme.outline.withValues(alpha: 0.1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.primaryBlue),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: theme.colorScheme.outline.withValues(alpha: 0.05)),
              ),
            ),
            validator: validator,
          ),
        ),
      ],
    );
  }
}
