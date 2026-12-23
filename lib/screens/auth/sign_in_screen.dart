// lib/screens/auth/sign_in_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../data/mock_data.dart';
import '../../services/backend_service.dart';
import '../../app/theme/app_colors.dart';
import '../../widgets/common/clay_card.dart';
import '../../widgets/common/avatar_widget.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _isSignUp = false;
  UserRole _selectedRole = UserRole.student;

  // Sign In Form Controllers
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  bool _obscureLoginPassword = true;
  bool _rememberMe = true;

  // Sign Up Form Controllers
  final _signupFormKey = GlobalKey<FormState>();
  final _signupNameController = TextEditingController();
  final _signupEmailController = TextEditingController();
  final _signupPasswordController = TextEditingController();
  final _signupConfirmPasswordController = TextEditingController();
  final _signupExtraController = TextEditingController();
  Department? _signupDept;
  String _signupYear = '3';
  bool _obscureSignupPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _fillDefaultLoginForRole(_selectedRole);
  }

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _signupNameController.dispose();
    _signupEmailController.dispose();
    _signupPasswordController.dispose();
    _signupConfirmPasswordController.dispose();
    _signupExtraController.dispose();
    super.dispose();
  }

  void _fillDefaultLoginForRole(UserRole role) {
    switch (role) {
      case UserRole.student:
        _loginEmailController.text = 'sit23co005@sairamtap.edu.in';
        _loginPasswordController.text = 'sairam123';
        break;
      case UserRole.staff:
        _loginEmailController.text = 'pachhaiammal.priya@sairam.edu.in';
        _loginPasswordController.text = 'sairam123';
        break;
      case UserRole.management:
        _loginEmailController.text = 'management@sairam.edu.in';
        _loginPasswordController.text = 'sairam123';
        break;
    }
  }

  void _onRoleChanged(UserRole role) {
    setState(() {
      _selectedRole = role;
      // Students cannot self-register; force Sign In view when Student is selected.
      if (role == UserRole.student) {
        _isSignUp = false;
      }
      _fillDefaultLoginForRole(role);
    });
  }

  void _handleSignIn() {
    final email = _loginEmailController.text.trim();
    final password = _loginPasswordController.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _selectedRole == UserRole.student
                ? 'Please enter your institutional email, Student ID, or Registration Number'
                : 'Please enter your institutional email or name',
          ),
        ),
      );
      return;
    }

    try {
      final success = context.read<DemoProvider>().loginWithCredentials(
        email: email,
        password: password,
        role: _selectedRole,
      );
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Signed in as ${_selectedRole.name[0].toUpperCase()}${_selectedRole.name.substring(1)}'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } on PolicyViolationException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _handleSignUp() {
    if (!(_signupFormKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_signupPasswordController.text != _signupConfirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    final name = _signupNameController.text.trim();
    final email = _signupEmailController.text.trim();
    final extra = _signupExtraController.text.trim();

    if (_signupDept == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your department before registering.')),
      );
      return;
    }

    final newUser = context.read<DemoProvider>().signUp(
      name: name,
      email: email,
      role: _selectedRole,
      department: _signupDept!,
      year: _selectedRole == UserRole.student ? _signupYear : null,
      title: _selectedRole != UserRole.student
          ? (extra.isNotEmpty ? extra : (_selectedRole == UserRole.staff ? 'Assistant Professor' : 'Administrator'))
          : null,
      batch: _selectedRole == UserRole.student ? '2022-2026' : null,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Welcome, ${newUser.name}! Your account has been created.'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 920;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: isWide ? _buildWideLayout(context) : _buildCompactLayout(context),
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    return Row(
      children: [
        // Left Campus Showcase Panel
        Expanded(
          flex: 5,
          child: Container(
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF3E7FC2), Color(0xFF6BAEE8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(
                            child: Text(
                              'S',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Sairam LinkUp',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                      ),
                      child: const Text(
                        'Sri Sairam Institute of Technology',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Your Unified Campus\nNetwork & Academic Hub',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.2,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Stay connected across departments with verified notices, schedules, campus events, and placement opportunities.',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white.withValues(alpha: 0.84),
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildFeatureItem(Icons.campaign_rounded, 'Real-time academic & department circulars'),
                    const SizedBox(height: 12),
                    _buildFeatureItem(Icons.school_rounded, 'CCE & engineering department directories'),
                    const SizedBox(height: 12),
                    _buildFeatureItem(Icons.work_rounded, 'Curated internships & placement drives'),
                    const Spacer(),
                    Text(
                      'NAAC A+ · NBA Accredited · Autonomous Institution',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.68),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Right Auth & Quick Access Column
        Expanded(
          flex: 6,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 36),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildAuthCard(),
                    const SizedBox(height: 20),
                    _buildQuickDemoPersonas(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.92),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactLayout(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3E7FC2), Color(0xFF6BAEE8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.22),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'S',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Sairam LinkUp',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Sri Sairam Institute of Technology · Community Portal',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _buildAuthCard(),
              const SizedBox(height: 20),
              _buildQuickDemoPersonas(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuthCard() {
    return ClayCard(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Role Selector
            const Text(
              'Select Your Portal Role',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildRoleChip(
                    role: UserRole.student,
                    label: 'Student',
                    icon: Icons.school_outlined,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildRoleChip(
                    role: UserRole.staff,
                    label: 'Staff',
                    icon: Icons.badge_outlined,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildRoleChip(
                    role: UserRole.management,
                    label: 'Management',
                    icon: Icons.account_balance_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Segmented Auth Switcher — Sign Up is ONLY available for Staff / Management
            if (_selectedRole == UserRole.student)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.clayBlue,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.22)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 16, color: AppColors.primaryDark),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Student accounts are pre-registered by the institution. Log in with your institutional email, Student ID, or Registration Number.',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildAuthTab(
                        label: 'Sign In',
                        icon: Icons.login_rounded,
                        isActive: !_isSignUp,
                        onTap: () => setState(() => _isSignUp = false),
                      ),
                    ),
                    Expanded(
                      child: _buildAuthTab(
                        label: 'Sign Up',
                        icon: Icons.person_add_outlined,
                        isActive: _isSignUp,
                        onTap: () => setState(() => _isSignUp = true),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),

            if (_selectedRole == UserRole.student || !_isSignUp)
              _buildSignInForm()
            else
              _buildSignUpForm(),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthTab({
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: isActive ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isActive ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleChip({
    required UserRole role,
    required String label,
    required IconData icon,
  }) {
    final isSelected = _selectedRole == role;
    return InkWell(
      onTap: () => _onRoleChanged(role),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.clayBlue : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignInForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${_selectedRole.name[0].toUpperCase()}${_selectedRole.name.substring(1)} Institutional Email / Name',
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _loginEmailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: _selectedRole == UserRole.student
                ? 'e.g. sit23co005@sairamtap.edu.in'
                : _selectedRole == UserRole.staff
                    ? 'e.g. pachhaiammal.priya@sairam.edu.in'
                    : 'e.g. management@sairam.edu.in',
            prefixIcon: const Icon(Icons.alternate_email_rounded, size: 19, color: AppColors.textMuted),
          ),
        ),
        const SizedBox(height: 14),

        const Text(
          'Password',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _loginPasswordController,
          obscureText: _obscureLoginPassword,
          decoration: InputDecoration(
            hintText: 'Enter your password',
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 19, color: AppColors.textMuted),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureLoginPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 19,
                color: AppColors.textMuted,
              ),
              onPressed: () => setState(() => _obscureLoginPassword = !_obscureLoginPassword),
            ),
          ),
        ),
        const SizedBox(height: 10),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                SizedBox(
                  height: 22,
                  width: 22,
                  child: Checkbox(
                    value: _rememberMe,
                    activeColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    onChanged: (v) => setState(() => _rememberMe = v ?? true),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Remember me',
                  style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                ),
              ],
            ),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password reset instructions sent to registered college email.')),
                );
              },
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              child: const Text(
                'Forgot password?',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        SizedBox(
          height: 46,
          child: ElevatedButton(
            onPressed: _handleSignIn,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Sign In as ${_selectedRole.name[0].toUpperCase()}${_selectedRole.name.substring(1)}',
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ),
        if (_selectedRole != UserRole.student) ...[
          const SizedBox(height: 14),
          Center(
            child: GestureDetector(
              onTap: () => setState(() => _isSignUp = true),
              child: RichText(
                text: const TextSpan(
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  children: [
                    TextSpan(text: "Don't have an account? "),
                    TextSpan(
                      text: 'Create an account',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSignUpForm() {
    return Form(
      key: _signupFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Full Name',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _signupNameController,
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your name' : null,
            decoration: const InputDecoration(
              hintText: 'e.g. Tanusree K / Dr. Pachhaiammal Priya',
              prefixIcon: Icon(Icons.person_outline_rounded, size: 19, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 12),

          const Text(
            'Institutional Email Address',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _signupEmailController,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Please enter your email';
              if (!v.contains('@')) return 'Enter a valid email address';
              return null;
            },
            decoration: const InputDecoration(
              hintText: 'e.g. yourname@sairam.edu.in',
              prefixIcon: Icon(Icons.email_outlined, size: 19, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Department (Permanent) *',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<Department>(
                      value: _signupDept,
                      hint: const Text('Select Dept', style: TextStyle(fontSize: 13)),
                      validator: (v) => v == null ? 'Select department' : null,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        prefixIcon: Icon(Icons.school_outlined, size: 19, color: AppColors.textMuted),
                      ),
                      items: Department.values.map((d) {
                        return DropdownMenuItem(
                          value: d,
                          child: Text(d.shortName, style: const TextStyle(fontSize: 13)),
                        );
                      }).toList(),
                      onChanged: (v) {
                        setState(() => _signupDept = v);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (_selectedRole == UserRole.student)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Year of Study',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _signupYear,
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          prefixIcon: Icon(Icons.calendar_today_rounded, size: 17, color: AppColors.textMuted),
                        ),
                        items: ['1', '2', '3', '4'].map((y) {
                          return DropdownMenuItem(
                            value: y,
                            child: Text('Year $y', style: const TextStyle(fontSize: 13)),
                          );
                        }).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _signupYear = v);
                        },
                      ),
                    ],
                  ),
                )
              else
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedRole == UserRole.staff ? 'Designation' : 'Office / Title',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _signupExtraController,
                        decoration: InputDecoration(
                          hintText: _selectedRole == UserRole.staff ? 'e.g. Assistant Prof.' : 'e.g. Dean / Director',
                          prefixIcon: const Icon(Icons.work_outline_rounded, size: 17, color: AppColors.textMuted),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(Icons.lock_outline_rounded, size: 13, color: AppColors.textMuted),
              SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Department selection is permanent and cannot be modified after signup.',
                  style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Password',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _signupPasswordController,
                      obscureText: _obscureSignupPassword,
                      validator: (v) => (v == null || v.length < 6) ? 'Min 6 chars' : null,
                      decoration: InputDecoration(
                        hintText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded, size: 17, color: AppColors.textMuted),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureSignupPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            size: 17,
                            color: AppColors.textMuted,
                          ),
                          onPressed: () => setState(() => _obscureSignupPassword = !_obscureSignupPassword),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Confirm',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _signupConfirmPasswordController,
                      obscureText: _obscureConfirmPassword,
                      validator: (v) => (v == null || v.isEmpty) ? 'Confirm password' : null,
                      decoration: InputDecoration(
                        hintText: 'Repeat',
                        prefixIcon: const Icon(Icons.lock_outline_rounded, size: 17, color: AppColors.textMuted),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            size: 17,
                            color: AppColors.textMuted,
                          ),
                          onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          SizedBox(
            height: 46,
            child: ElevatedButton(
              onPressed: _handleSignUp,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Create ${_selectedRole.name[0].toUpperCase()}${_selectedRole.name.substring(1)} Account',
                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.check_circle_outline_rounded, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          Center(
            child: GestureDetector(
              onTap: () => setState(() => _isSignUp = false),
              child: RichText(
                text: const TextSpan(
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  children: [
                    TextSpan(text: 'Already registered? '),
                    TextSpan(
                      text: 'Sign In',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickDemoPersonas(BuildContext context) {
    return ClayCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.bolt_rounded, color: AppColors.primary, size: 18),
                SizedBox(width: 6),
                Text(
                  'Quick Access · 1-Click Demo Login',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...demoUsers.map((user) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  leading: AvatarWidget(
                    name: user.name,
                    role: user.role,
                    radius: 18,
                  ),
                  title: Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    user.role == UserRole.student
                        ? '${user.roleLabel} · Year ${user.year} ${user.department.shortName}'
                        : '${user.roleLabel} · ${user.title ?? user.department.shortName}',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                  ),
                  trailing: OutlinedButton(
                    onPressed: () {
                      context.read<DemoProvider>().signIn(user);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Continue', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
