import 'package:flutter/material.dart';
import 'pages/medical_history_page.dart';
import 'theme/sehatku_theme.dart';
import 'widgets/wellness_widgets.dart';

void main() {
  runApp(const HealthApp());
}

class HealthApp extends StatelessWidget {
  const HealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sehatku',
      theme: SehatkuTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _registeredName;
  String? _registeredEmail;
  String? _registeredPassword;
  bool _isAuthenticated = false;

  @override
  Widget build(BuildContext context) {
    if (_isAuthenticated) {
      return HealthDashboard(
        userName: _registeredName ?? '',
        userEmail: _registeredEmail ?? '',
        onSignOut: () => setState(() => _isAuthenticated = false),
      );
    }

    return AuthPage(
      hasAccount: _registeredEmail != null,
      onRegister: (name, email, password) {
        setState(() {
          _registeredName = name;
          _registeredEmail = email;
          _registeredPassword = password;
          _isAuthenticated = true;
        });
      },
      onLogin: (email, password) {
        if (email == _registeredEmail && password == _registeredPassword) {
          setState(() => _isAuthenticated = true);
          return true;
        }
        return false;
      },
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({
    super.key,
    required this.hasAccount,
    required this.onRegister,
    required this.onLogin,
  });

  final bool hasAccount;
  final void Function(String name, String email, String password) onRegister;
  final bool Function(String email, String password) onLogin;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegisterMode = false;
  bool _hidePassword = true;
  String? _authError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AuthPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hasAccount && !oldWidget.hasAccount) {
      _isRegisterMode = false;
      _passwordController.clear();
      _authError = null;
    }
  }

  void _switchMode(bool register) {
    setState(() {
      _isRegisterMode = register;
      _authError = null;
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;

    if (_isRegisterMode) {
      widget.onRegister(_nameController.text.trim(), email, password);
      return;
    }

    if (!widget.hasAccount) {
      setState(() => _authError = 'Silakan daftar terlebih dahulu.');
      return;
    }

    if (!widget.onLogin(email, password)) {
      setState(() => _authError = 'Email atau kata sandi tidak sesuai.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -120,
            left: -80,
            child: AmbientGlow(
              size: 360,
              color: SehatkuColors.vibrantEmerald,
              opacity: 0.10,
            ),
          ),
          Positioned(
            bottom: -140,
            right: -80,
            child: AmbientGlow(
              size: 420,
              color: SehatkuColors.regalTeal,
              opacity: 0.08,
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 36 : 20,
                  vertical: 16,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isWide ? 1060 : 460),
                  child: isWide
                      ? IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Expanded(
                                flex: 11,
                                child: _AuthWelcomePanel(),
                              ),
                              const SizedBox(width: 36),
                              Expanded(flex: 10, child: _buildFormCard(true)),
                            ],
                          ),
                        )
                      : _buildFormCard(false),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard(bool isWide) {
    return Container(
      padding: EdgeInsets.all(isWide ? 32 : 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: SehatkuColors.mistBorder),
        boxShadow: SehatkuColors.elevatedShadow,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isWide) ...[
              Row(
                children: [
                  const Expanded(child: SehatkuBrand()),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: SehatkuColors.softTint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_user_rounded,
                          size: 12,
                          color: SehatkuColors.primaryTeal,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Resmi',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: SehatkuColors.primaryTeal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
            ],
            Text(
              _isRegisterMode ? 'Buat akun Sehatku' : 'Selamat datang kembali',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
                color: SehatkuColors.inkPrimary,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              _isRegisterMode
                  ? 'Daftar untuk mulai menjaga kesehatan Anda.'
                  : 'Masuk untuk melanjutkan ke ekosistem kesehatan Anda.',
              style: const TextStyle(
                fontSize: 12.5,
                color: SehatkuColors.inkMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            if (_isRegisterMode) ...[
              _buildInput(
                controller: _nameController,
                label: 'Nama lengkap',
                hint: 'Masukkan nama lengkap Anda',
                icon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama lengkap wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
            ],
            _buildInput(
              controller: _emailController,
              label: 'Email',
              hint: 'nama@email.com',
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) return 'Email wajib diisi';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                  return 'Masukkan alamat email yang valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _buildInput(
              controller: _passwordController,
              label: 'Kata sandi',
              hint: 'Minimal 8 karakter',
              icon: Icons.lock_outline_rounded,
              obscureText: _hidePassword,
              suffix: IconButton(
                tooltip: _hidePassword
                    ? 'Tampilkan kata sandi'
                    : 'Sembunyikan kata sandi',
                onPressed: () => setState(() => _hidePassword = !_hidePassword),
                icon: Icon(
                  _hidePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 19,
                  color: SehatkuColors.inkMuted,
                ),
              ),
              validator: (value) {
                final password = value ?? '';
                if (password.isEmpty) return 'Kata sandi wajib diisi';
                if (password.length < 8) {
                  return 'Kata sandi minimal 8 karakter';
                }
                return null;
              },
            ),
            if (_authError != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: SehatkuColors.coralSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: SehatkuColors.coralAlert.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: SehatkuColors.coralAlert,
                      size: 18,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        _authError!,
                        style: const TextStyle(
                          color: Color(0xFFB33A3A),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: SehatkuColors.regalTeal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  _isRegisterMode ? 'Daftar' : 'Masuk',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    _isRegisterMode
                        ? 'Sudah punya akun? '
                        : 'Belum punya akun? ',
                    style: const TextStyle(
                      color: SehatkuColors.inkMuted,
                      fontSize: 12.5,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _switchMode(!_isRegisterMode),
                    style: TextButton.styleFrom(
                      foregroundColor: SehatkuColors.primaryTeal,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      _isRegisterMode ? 'Masuk' : 'Daftar',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: SehatkuColors.subtleSurface,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 15,
                    color: SehatkuColors.inkMuted,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Enkripsi privasi aktif • Sesi demo lokal berjalan aman di perangkat Anda.',
                      style: TextStyle(
                        color: SehatkuColors.inkMuted,
                        fontSize: 10.5,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    bool obscureText = false,
    Widget? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: SehatkuColors.inkSecondary,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          obscureText: obscureText,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: SehatkuColors.inkPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: SehatkuColors.inkSubtle,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
            prefixIcon: Icon(icon, size: 19, color: SehatkuColors.inkMuted),
            suffixIcon: suffix,
            filled: true,
            fillColor: SehatkuColors.subtleSurface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: SehatkuColors.mistBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: SehatkuColors.mistBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: SehatkuColors.primaryTeal,
                width: 1.5,
              ),
            ),
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }
}

class _AuthWelcomePanel extends StatelessWidget {
  const _AuthWelcomePanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 500),
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        gradient: SehatkuColors.executiveGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: SehatkuColors.elevatedShadow,
      ),
      child: Stack(
        children: [
          const Positioned(
            right: -50,
            top: -50,
            child: AmbientGlow(size: 240, opacity: 0.16),
          ),
          const Positioned(
            left: -40,
            bottom: -40,
            child: AmbientGlow(
              size: 200,
              color: SehatkuColors.mintGlow,
              opacity: 0.14,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SehatkuBrand(light: true),
              const SizedBox(height: 36),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.workspace_premium_rounded,
                          color: SehatkuColors.mintGlow,
                          size: 15,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'EKOSISTEM KESEHATAN EKSEKUTIF',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Kesehatan Anda,\nPrioritas Utama Kami.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      height: 1.18,
                      letterSpacing: -0.7,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Konsultasi dokter spesialis terkurasi, pemantauan biometrik harian, dan wawasan medis terpercaya dalam satu platform berkelas dunia.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.86),
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: _AuthStatPill(
                        value: '120+',
                        label: 'Dokter Spesialis',
                      ),
                    ),
                    Expanded(
                      child: _AuthStatPill(
                        value: '24/7',
                        label: 'Siaga Darurat',
                      ),
                    ),
                    Expanded(
                      child: _AuthStatPill(
                        value: '4.9★',
                        label: 'Kepuasan Pasien',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AuthStatPill extends StatelessWidget {
  const _AuthStatPill({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class HealthDashboard extends StatefulWidget {
  const HealthDashboard({
    super.key,
    required this.onSignOut,
    required this.userName,
    required this.userEmail,
  });

  final VoidCallback onSignOut;
  final String userName;
  final String userEmail;

  @override
  State<HealthDashboard> createState() => _HealthDashboardState();
}

class _HealthDashboardState extends State<HealthDashboard> {
  int _selectedIndex = 0;
  final Set<int> _readNotificationIds = {};
  final Set<String> _bookmarkedArticleTitles = {};

  // Interactive daily wellness states
  int _waterGlasses = 5;
  static const int _waterGoal = 8;
  final Set<int> _takenMedicationIds = {1};
  String? _appointmentSpecialtyFilter;

  late String _displayName;
  late String _displayEmail;

  @override
  void initState() {
    super.initState();
    _displayName = widget.userName.trim().isEmpty
        ? 'Rina Amelia'
        : widget.userName.trim();
    _displayEmail = widget.userEmail.trim().isEmpty
        ? 'rina.amelia@email.com'
        : widget.userEmail.trim();
  }

  String get _firstName => _displayName.split(' ').first;

  bool get _hasUnreadNotifications =>
      _readNotificationIds.length < _healthNotifications.length;

  int get _unreadCount => _healthNotifications
      .where((n) => !_readNotificationIds.contains(n.id))
      .length;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      body: SafeArea(
        child: isWide
            ? Row(
                children: [
                  _buildSideNavigation(),
                  Expanded(child: _buildSelectedPage(isWide)),
                ],
              )
            : _buildSelectedPage(isWide),
      ),
      bottomNavigationBar: isWide || _selectedIndex >= 5
          ? null
          : _buildBottomNavigation(),
      floatingActionButton: isWide || _selectedIndex >= 5
          ? null
          : Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SehatkuColors.emergencyGradient,
                boxShadow: SehatkuColors.glowShadow(SehatkuColors.coralAlert),
              ),
              child: FloatingActionButton(
                onPressed: () => _showEmergencyDialog(context),
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                elevation: 0,
                tooltip: 'Layanan Darurat SOS',
                shape: const CircleBorder(),
                child: const Icon(Icons.emergency_rounded, size: 26),
              ),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildSelectedPage(bool isWide) {
    switch (_selectedIndex) {
      case 1:
        return AppointmentPage(
          onProfileTap: _openProfile,
          onNotificationsTap: _openNotifications,
          initialSpecialtyFilter: _appointmentSpecialtyFilter,
          onClearSpecialtyFilter: () =>
              setState(() => _appointmentSpecialtyFilter = null),
        );
      case 2:
        return MedicalHistoryPage(
          onProfileTap: _openProfile,
          onNotificationsTap: _openNotifications,
          onBookAppointment: () => setState(() => _selectedIndex = 1),
        );
      case 3:
        return ArticlesPage(
          onProfileTap: _openProfile,
          bookmarkedTitles: _bookmarkedArticleTitles,
          onToggleBookmark: _toggleArticleBookmark,
        );
      case 4:
        return ProfilePage(
          onSignOut: widget.onSignOut,
          initialName: _displayName,
          initialEmail: _displayEmail,
          onProfileUpdated: (name, email) {
            setState(() {
              _displayName = name;
              _displayEmail = email;
            });
          },
          onOpenHistory: () => setState(() => _selectedIndex = 2),
        );
      case 5:
        return NotificationsPage(
          onProfileTap: _openProfile,
          readNotificationIds: _readNotificationIds,
          onNotificationRead: _markNotificationRead,
          onReadAll: _markAllNotificationsRead,
          onBack: _openHome,
        );
      case 6:
        return CheckupPage(
          onBack: _openHome,
          onBookAppointment: () => setState(() => _selectedIndex = 1),
        );
      default:
        return _buildDashboardContent(isWide);
    }
  }

  void _openHome() => setState(() => _selectedIndex = 0);
  void _openProfile() => setState(() => _selectedIndex = 4);
  void _openNotifications() => setState(() => _selectedIndex = 5);
  void _openCheckup() => setState(() => _selectedIndex = 6);
  void _openHistory() => setState(() => _selectedIndex = 2);

  void _openAppointmentWithSpecialty(String? specialty) {
    setState(() {
      _appointmentSpecialtyFilter = specialty;
      _selectedIndex = 1;
    });
  }

  void _toggleArticleBookmark(String title) {
    setState(() {
      if (_bookmarkedArticleTitles.contains(title)) {
        _bookmarkedArticleTitles.remove(title);
      } else {
        _bookmarkedArticleTitles.add(title);
      }
    });
  }

  void _markNotificationRead(int id) {
    setState(() => _readNotificationIds.add(id));
  }

  void _markAllNotificationsRead() {
    setState(() {
      _readNotificationIds.addAll(
        _healthNotifications.map((notification) => notification.id),
      );
    });
  }

  Widget _buildSideNavigation() {
    return Container(
      width: 256,
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: SehatkuColors.mistBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: SehatkuBrand(),
          ),
          const SizedBox(height: 32),
          const Padding(
            padding: EdgeInsets.only(left: 12, bottom: 8),
            child: Text(
              'MENU UTAMA',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: SehatkuColors.inkSubtle,
              ),
            ),
          ),
          _navItem(Icons.grid_view_rounded, 'Beranda', 0),
          _navItem(Icons.calendar_month_rounded, 'Janji Temu', 1),
          _navItem(Icons.monitor_heart_rounded, 'Riwayat', 2),
          _navItem(Icons.article_rounded, 'Artikel', 3),
          const Spacer(),
          // Desktop Emergency SOS Card
          Material(
            color: SehatkuColors.coralSurface,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: () => _showEmergencyDialog(context),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: SehatkuColors.coralAlert.withValues(alpha: 0.22),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.emergency_rounded,
                      color: SehatkuColors.coralAlert,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Darurat Medis 24/7',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFB33A3A),
                            ),
                          ),
                          Text(
                            'Ambulans & IGD Siaga',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFFC25555),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _navItem(Icons.person_rounded, 'Profil', 4),
          const Divider(height: 22),
          Row(
            children: [
              SehatkuProfileAvatar(onTap: _openProfile, radius: 21),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: SehatkuColors.inkPrimary,
                      ),
                    ),
                    const Text(
                      'Member Prioritas',
                      style: TextStyle(
                        color: SehatkuColors.primaryTeal,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final selected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected ? SehatkuColors.softTint : Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: () => setState(() => _selectedIndex = index),
          borderRadius: BorderRadius.circular(13),
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected
                      ? SehatkuColors.regalTeal
                      : SehatkuColors.inkMuted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: selected
                          ? SehatkuColors.regalTeal
                          : SehatkuColors.inkSecondary,
                    ),
                  ),
                ),
                if (selected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: SehatkuColors.primaryTeal,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Color(0x0F0A3832),
            blurRadius: 24,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: BottomAppBar(
        height: 78,
        shape: const CircularNotchedRectangle(),
        notchMargin: 9,
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _bottomItem(Icons.grid_view_rounded, 'Beranda', 0),
            _bottomItem(Icons.calendar_month_rounded, 'Janji', 1),
            const SizedBox(width: 48),
            _bottomItem(Icons.article_rounded, 'Artikel', 3),
            _bottomItem(Icons.person_rounded, 'Profil', 4),
          ],
        ),
      ),
    );
  }

  Widget _bottomItem(IconData icon, String label, int index) {
    final selected = _selectedIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedIndex = index),
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: selected ? SehatkuColors.softTint : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: selected
                    ? SehatkuColors.regalTeal
                    : SehatkuColors.inkSubtle,
                size: 21,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected
                    ? SehatkuColors.regalTeal
                    : SehatkuColors.inkSubtle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardContent(bool isWide) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isWide ? 36 : 20, 20, isWide ? 36 : 20, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(isWide),
              const SizedBox(height: 22),
              if (!isWide) ...[
                _buildSearch(),
                const SizedBox(height: 18),
              ],
              LayoutBuilder(
                builder: (context, constraints) {
                  final twoPane = constraints.maxWidth >= 800;
                  final leftWidth = twoPane
                      ? constraints.maxWidth * 0.65
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 22,
                    runSpacing: 22,
                    children: [
                      SizedBox(
                        width: leftWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _HealthBanner(
                              onStartCheck: _openCheckup,
                              onOpenHistory: _openHistory,
                            ),
                            const SizedBox(height: 26),
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Layanan Kesehatan',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.3,
                                      color: SehatkuColors.inkPrimary,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () =>
                                      _openAppointmentWithSpecialty(null),
                                  icon: const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 15,
                                  ),
                                  iconAlignment: IconAlignment.end,
                                  label: const Text('Semua Poli'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: SehatkuColors.primaryTeal,
                                    textStyle: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _buildServices(leftWidth),
                            const SizedBox(height: 26),
                            const Text(
                              'Rutinitas & Kebugaran Hari Ini',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                                color: SehatkuColors.inkPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            DailyWellnessTracker(
                              waterGlasses: _waterGlasses,
                              waterGoal: _waterGoal,
                              onAddWater: () =>
                                  setState(() => _waterGlasses += 1),
                              onRemoveWater: () =>
                                  setState(() => _waterGlasses -= 1),
                              takenMedicationIds: _takenMedicationIds,
                              onToggleMedication: (id) {
                                setState(() {
                                  if (_takenMedicationIds.contains(id)) {
                                    _takenMedicationIds.remove(id);
                                  } else {
                                    _takenMedicationIds.add(id);
                                  }
                                });
                              },
                              onOpenHistory: _openHistory,
                            ),
                            if (!twoPane) ...[
                              const SizedBox(height: 26),
                              _SidePanel(
                                onProfileTap: _openProfile,
                                onOpenHistory: _openHistory,
                                onOpenAppointments: () =>
                                    _openAppointmentWithSpecialty(null),
                              ),
                            ],
                            const SizedBox(height: 26),
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Artikel untuk Anda',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.3,
                                      color: SehatkuColors.inkPrimary,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      setState(() => _selectedIndex = 3),
                                  style: TextButton.styleFrom(
                                    foregroundColor: SehatkuColors.primaryTeal,
                                    textStyle: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  child: const Text('Eksplorasi'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _ArticleList(
                              onOpenArticles: () =>
                                  setState(() => _selectedIndex = 3),
                            ),
                          ],
                        ),
                      ),
                      if (twoPane)
                        SizedBox(
                          width: constraints.maxWidth - leftWidth - 22,
                          child: _SidePanel(
                            onProfileTap: _openProfile,
                            onOpenHistory: _openHistory,
                            onOpenAppointments: () =>
                                _openAppointmentWithSpecialty(null),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isWide) {
    return Row(
      children: [
        if (!isWide) ...[
          const SehatkuBrand(compact: true),
          const SizedBox(width: 12),
        ],
        if (isWide)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Selamat Pagi, $_firstName!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          color: SehatkuColors.inkPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: SehatkuColors.softTint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 13,
                            color: SehatkuColors.primaryTeal,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Kondisi Stabil',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: SehatkuColors.primaryTeal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Bagaimana kesehatan dan kebugaran Anda hari ini?',
                  style: TextStyle(color: SehatkuColors.inkMuted, fontSize: 13),
                ),
              ],
            ),
          ),
        if (isWide) SizedBox(width: 310, child: _buildSearch()),
        if (isWide) const SizedBox(width: 12),
        if (!isWide)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selamat Pagi!',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: SehatkuColors.inkMuted,
                  ),
                ),
                Text(
                  _displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: SehatkuColors.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
        Stack(
          children: [
            IconButton(
              onPressed: _openNotifications,
              tooltip: 'Notifikasi',
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                minimumSize: const Size(44, 44),
                side: const BorderSide(color: SehatkuColors.mistBorder),
              ),
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: SehatkuColors.inkPrimary,
              ),
            ),
            if (_hasUnreadNotifications)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
                  decoration: const BoxDecoration(
                    color: SehatkuColors.coralAlert,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$_unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (!isWide) const SizedBox(width: 8),
        if (!isWide) SehatkuProfileAvatar(onTap: _openProfile),
      ],
    );
  }

  Widget _buildSearch() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SehatkuColors.mistBorder),
        boxShadow: SehatkuColors.softShadow,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            color: SehatkuColors.inkMuted,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              onSubmitted: (query) {
                if (query.trim().isNotEmpty) {
                  _openAppointmentWithSpecialty(null);
                }
              },
              decoration: const InputDecoration(
                hintText: 'Cari dokter, spesialis, atau layanan...',
                hintStyle: TextStyle(
                  color: SehatkuColors.inkSubtle,
                  fontSize: 13,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServices(double availableWidth) {
    if (!availableWidth.isFinite || availableWidth <= 14) {
      return const SizedBox.shrink();
    }

    final compact = availableWidth < 520;
    final itemWidth = compact
        ? (availableWidth - 14) / 2
        : (availableWidth - 42) / 4;
    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: [
        SizedBox(
          width: itemWidth,
          child: _ServiceCard(
            icon: Icons.medical_services_rounded,
            title: 'Dokter Umum',
            subtitle: 'Konsultasi primer',
            color: SehatkuColors.primaryTeal,
            onTap: () => _openAppointmentWithSpecialty('Dokter Umum'),
          ),
        ),
        SizedBox(
          width: itemWidth,
          child: _ServiceCard(
            icon: Icons.favorite_rounded,
            title: 'Kesehatan Jantung',
            subtitle: 'Kardiologi klinis',
            color: const Color(0xFFE56B6F),
            onTap: () => _openAppointmentWithSpecialty('Dokter Jantung'),
          ),
        ),
        SizedBox(
          width: itemWidth,
          child: _ServiceCard(
            icon: Icons.psychology_rounded,
            title: 'Kesehatan Mental',
            subtitle: 'Psikolog & terapi',
            color: SehatkuColors.royalIndigo,
            onTap: () => _openAppointmentWithSpecialty('Psikolog Klinis'),
          ),
        ),
        SizedBox(
          width: itemWidth,
          child: _ServiceCard(
            icon: Icons.monitor_heart_rounded,
            title: 'Rekam & Analitik',
            subtitle: 'BMI & tanda vital',
            color: SehatkuColors.champagneGold,
            onTap: _openHistory,
          ),
        ),
      ],
    );
  }

  void _showEmergencyDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: SehatkuColors.coralSurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.emergency_rounded,
                color: SehatkuColors.coralAlert,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Pusat Siaga Darurat',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tim respons medis cepat 24 jam siap mendampingi kondisi gawat darurat Anda.',
                style: TextStyle(
                  fontSize: 13,
                  color: SehatkuColors.inkSecondary,
                  height: 1.45,
                ),
              ),
              SizedBox(height: 14),
              _EmergencyContactTile(
                title: 'Ambulans Gawat Darurat Nasional',
                number: '119',
                icon: Icons.local_hospital_rounded,
              ),
              SizedBox(height: 8),
              _EmergencyContactTile(
                title: 'IGD Eksekutif Sehatku 24 Jam',
                number: '1500-889',
                icon: Icons.support_agent_rounded,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Layanan darurat akan segera terhubung'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: SehatkuColors.coralAlert,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.call_rounded, size: 17),
            label: const Text('Hubungi Sekarang'),
          ),
        ],
      ),
    );
  }
}

class _EmergencyContactTile extends StatelessWidget {
  const _EmergencyContactTile({
    required this.title,
    required this.number,
    required this.icon,
  });

  final String title;
  final String number;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: SehatkuColors.subtleSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SehatkuColors.mistBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: SehatkuColors.coralAlert, size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: SehatkuColors.inkPrimary,
              ),
            ),
          ),
          Text(
            number,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: SehatkuColors.coralAlert,
            ),
          ),
        ],
      ),
    );
  }
}

class AppointmentPage extends StatefulWidget {
  const AppointmentPage({
    super.key,
    required this.onProfileTap,
    required this.onNotificationsTap,
    this.initialSpecialtyFilter,
    this.onClearSpecialtyFilter,
  });

  final VoidCallback onProfileTap;
  final VoidCallback onNotificationsTap;
  final String? initialSpecialtyFilter;
  final VoidCallback? onClearSpecialtyFilter;

  @override
  State<AppointmentPage> createState() => _AppointmentPageState();
}

class _AppointmentPageState extends State<AppointmentPage> {
  int _activeTab = 0;
  int _selectedDate = 2;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  final _dates = const [
    (day: 'Sen', date: '30'),
    (day: 'Sel', date: '1'),
    (day: 'Rab', date: '2'),
    (day: 'Kam', date: '3'),
    (day: 'Jum', date: '4'),
    (day: 'Sab', date: '5'),
  ];

  static const _doctors = [
    (
      name: 'dr. Maya Putri',
      specialty: 'Dokter Umum',
      hospital: 'Klinik Utama Sehatku',
      time: '09:30 - 10:00',
      experience: '8 tahun pengalaman',
      rating: '4.9',
      fee: 'Rp 150.000',
    ),
    (
      name: 'dr. Arman Wijaya',
      specialty: 'Dokter Jantung',
      hospital: 'Pusat Kardiovaskular Terpadu',
      time: '11:00 - 11:30',
      experience: '12 tahun pengalaman',
      rating: '4.8',
      fee: 'Rp 320.000',
    ),
    (
      name: 'dr. Sinta Lestari',
      specialty: 'Psikolog Klinis',
      hospital: 'Ruang Konseling Harmoni',
      time: '13:30 - 14:00',
      experience: '6 tahun pengalaman',
      rating: '4.9',
      fee: 'Rp 250.000',
    ),
    (
      name: 'dr. Hendra Kusuma, Sp.A',
      specialty: 'Dokter Anak',
      hospital: 'Poli Tumbuh Kembang Anak',
      time: '15:30 - 16:00',
      experience: '10 tahun pengalaman',
      rating: '5.0',
      fee: 'Rp 275.000',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final specialtyFilter = widget.initialSpecialtyFilter;
    final visibleDoctors = _doctors.where((d) {
      final matchesFilter =
          specialtyFilter == null || d.specialty == specialtyFilter;
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch =
          q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.specialty.toLowerCase().contains(q) ||
          d.hospital.toLowerCase().contains(q);
      return matchesFilter && matchesSearch;
    }).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isWide ? 36 : 20, 20, isWide ? 36 : 20, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (!isWide) const SehatkuBrand(compact: true),
                  if (!isWide) const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Janji Temu',
                          style: TextStyle(
                            fontSize: isWide ? 24 : 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            color: SehatkuColors.inkPrimary,
                          ),
                        ),
                        if (isWide)
                          const Text(
                            'Jadwalkan sesi tatap muka maupun telekonsultasi eksklusif',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: SehatkuColors.inkMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onNotificationsTap,
                    tooltip: 'Notifikasi',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      minimumSize: const Size(44, 44),
                      side: const BorderSide(color: SehatkuColors.mistBorder),
                    ),
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: SehatkuColors.inkPrimary,
                    ),
                  ),
                  if (!isWide) const SizedBox(width: 8),
                  if (!isWide) SehatkuProfileAvatar(onTap: widget.onProfileTap),
                ],
              ),
              const SizedBox(height: 22),
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: SehatkuColors.mistBorder),
                  boxShadow: SehatkuColors.softShadow,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      color: SehatkuColors.inkMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _searchQuery = v),
                        decoration: const InputDecoration(
                          hintText: 'Cari dokter atau spesialis',
                          hintStyle: TextStyle(
                            color: SehatkuColors.inkSubtle,
                            fontSize: 13,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    if (_searchQuery.isNotEmpty)
                      IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                  ],
                ),
              ),
              if (specialtyFilter != null) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    InputChip(
                      label: Text('Filter: $specialtyFilter'),
                      onDeleted: widget.onClearSpecialtyFilter,
                      backgroundColor: SehatkuColors.softTint,
                      labelStyle: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: SehatkuColors.regalTeal,
                      ),
                      deleteIconColor: SehatkuColors.regalTeal,
                      side: BorderSide.none,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wideContent = constraints.maxWidth >= 760;
                  final doctorWidth = wideContent
                      ? (constraints.maxWidth - 20) / 2
                      : constraints.maxWidth;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5EFEC),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _tabButton('Mendatang', 0),
                            _tabButton('Selesai', 1),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Desember 2026',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: SehatkuColors.inkPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              if (_selectedDate > 0) {
                                setState(() => _selectedDate -= 1);
                              }
                            },
                            icon: const Icon(Icons.chevron_left_rounded),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                              side: const BorderSide(
                                color: SehatkuColors.mistBorder,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () {
                              if (_selectedDate < _dates.length - 1) {
                                setState(() => _selectedDate += 1);
                              }
                            },
                            icon: const Icon(Icons.chevron_right_rounded),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                              side: const BorderSide(
                                color: SehatkuColors.mistBorder,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 82,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _dates.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final selected = _selectedDate == index;
                            final item = _dates[index];
                            return InkWell(
                              onTap: () =>
                                  setState(() => _selectedDate = index),
                              borderRadius: BorderRadius.circular(16),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 66,
                                decoration: BoxDecoration(
                                  gradient: selected
                                      ? SehatkuColors.executiveGradient
                                      : null,
                                  color: selected ? null : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: selected
                                        ? SehatkuColors.regalTeal
                                        : SehatkuColors.mistBorder,
                                  ),
                                  boxShadow: selected
                                      ? SehatkuColors.glowShadow(
                                          SehatkuColors.primaryTeal,
                                        )
                                      : null,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      item.day,
                                      style: TextStyle(
                                        color: selected
                                            ? const Color(0xFFD9FFF8)
                                            : SehatkuColors.inkMuted,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      item.date,
                                      style: TextStyle(
                                        color: selected
                                            ? Colors.white
                                            : SehatkuColors.inkPrimary,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 26),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _activeTab == 0
                                  ? 'Dokter Tersedia'
                                  : 'Riwayat Konsultasi',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: SehatkuColors.inkPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '${visibleDoctors.length} spesialis',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: SehatkuColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 20,
                        runSpacing: 16,
                        children: [
                          for (final doc in visibleDoctors)
                            SizedBox(
                              width: doctorWidth,
                              child: _DoctorAppointmentCard(
                                name: doc.name,
                                specialty: doc.specialty,
                                hospital: doc.hospital,
                                time: doc.time,
                                experience: doc.experience,
                                rating: doc.rating,
                                fee: doc.fee,
                                completed: _activeTab == 1,
                                onProfileTap: widget.onProfileTap,
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    final selected = _activeTab == index;
    return InkWell(
      onTap: () => setState(() => _activeTab = index),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x140A3832),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? SehatkuColors.regalTeal : SehatkuColors.inkMuted,
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _DoctorAppointmentCard extends StatelessWidget {
  const _DoctorAppointmentCard({
    required this.name,
    required this.specialty,
    required this.hospital,
    required this.time,
    required this.experience,
    required this.rating,
    required this.fee,
    required this.completed,
    required this.onProfileTap,
  });

  final String name;
  final String specialty;
  final String hospital;
  final String time;
  final String experience;
  final String rating;
  final String fee;
  final bool completed;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return ExecutiveCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: SehatkuColors.softTint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: SehatkuProfileAvatar(
                    onTap: onProfileTap,
                    radius: 25,
                    iconSize: 28,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: SehatkuColors.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      specialty,
                      style: const TextStyle(
                        color: SehatkuColors.primaryTeal,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$experience • $hospital',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: SehatkuColors.inkMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: SehatkuColors.goldSurface,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: SehatkuColors.champagneGold,
                      size: 14,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      rating,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: SehatkuColors.inkPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: SehatkuColors.subtleSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: SehatkuColors.mistBorder),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 16,
                  color: SehatkuColors.primaryTeal,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    '$time  •  $fee',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: SehatkuColors.inkPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: completed
                      ? null
                      : () => _showBookingDialog(context, name, time, fee),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SehatkuColors.regalTeal,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFE6EEEC),
                    disabledForegroundColor: SehatkuColors.inkMuted,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    minimumSize: const Size(92, 38),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    completed ? 'Selesai' : 'Buat Janji',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showBookingDialog(
    BuildContext context,
    String doctorName,
    String slot,
    String consultFee,
  ) {
    String mode = 'Tatap Muka di Klinik';
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setModalState) => AlertDialog(
          title: const Text(
            'Konfirmasi Janji',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Buat janji konsultasi dengan $doctorName pada pukul $slot ($consultFee)?',
                style: const TextStyle(
                  fontSize: 13,
                  color: SehatkuColors.inkSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Metode Konsultasi',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: SehatkuColors.inkPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in [
                    'Tatap Muka di Klinik',
                    'Video Call HD',
                  ])
                    ChoiceChip(
                      label: Text(option),
                      selected: mode == option,
                      showCheckmark: false,
                      onSelected: (_) => setModalState(() => mode = option),
                      selectedColor: SehatkuColors.softTint,
                      labelStyle: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: mode == option
                            ? SehatkuColors.regalTeal
                            : SehatkuColors.inkSecondary,
                      ),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Janji dengan $doctorName ($mode) berhasil dibuat',
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: SehatkuColors.regalTeal,
                foregroundColor: Colors.white,
              ),
              child: const Text('Konfirmasi'),
            ),
          ],
        ),
      ),
    );
  }
}

class CheckupPage extends StatefulWidget {
  const CheckupPage({
    super.key,
    required this.onBack,
    required this.onBookAppointment,
  });

  final VoidCallback onBack;
  final VoidCallback onBookAppointment;

  @override
  State<CheckupPage> createState() => _CheckupPageState();
}

class _CheckupPageState extends State<CheckupPage> {
  static const _reasons = [
    ('Keluhan saat ini', Icons.healing_rounded),
    ('Pemeriksaan rutin', Icons.health_and_safety_rounded),
    ('Gaya hidup sehat', Icons.eco_rounded),
  ];

  static const _topics = [
    'Demam atau flu',
    'Nyeri atau pegal',
    'Pencernaan',
    'Tidur atau energi',
    'Stres atau suasana hati',
    'Lainnya',
  ];

  static const _durations = ['Hari ini', '1–7 hari', 'Lebih dari 1 minggu'];

  String? _selectedReason;
  final Set<String> _selectedTopics = {};
  String? _selectedDuration;
  String? _formError;
  bool _showSummary = false;

  void _continue() {
    if (_selectedReason == null) {
      setState(() => _formError = 'Pilih tujuan pemeriksaan terlebih dahulu.');
      return;
    }

    if (_selectedReason == 'Keluhan saat ini' &&
        (_selectedTopics.isEmpty || _selectedDuration == null)) {
      setState(() {
        _formError = 'Pilih keluhan dan sudah berapa lama dirasakan.';
      });
      return;
    }

    setState(() {
      _formError = null;
      _showSummary = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isWide ? 36 : 20, 20, isWide ? 36 : 20, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: _showSummary
                        ? () => setState(() => _showSummary = false)
                        : widget.onBack,
                    tooltip: _showSummary
                        ? 'Ubah jawaban'
                        : 'Kembali ke beranda',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: SehatkuColors.mistBorder),
                    ),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Pemeriksaan Mandiri',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: SehatkuColors.inkPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: SehatkuColors.softTint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _showSummary ? 'Langkah 2/2' : 'Langkah 1/2',
                      style: const TextStyle(
                        color: SehatkuColors.regalTeal,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: _showSummary ? 1 : 0.5,
                  minHeight: 7,
                  backgroundColor: const Color(0xFFE2ECE9),
                  valueColor: const AlwaysStoppedAnimation(
                    SehatkuColors.primaryTeal,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (_showSummary) _buildSummary() else _buildQuestions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestions() {
    final compact = MediaQuery.sizeOf(context).width < 480;
    return ExecutiveCard(
      padding: EdgeInsets.all(compact ? 18 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Apa yang ingin Anda periksa?',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: SehatkuColors.inkPrimary,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Pilih tujuan yang paling sesuai untuk ringkasan konsultasi Anda.',
            style: TextStyle(
              color: SehatkuColors.inkMuted,
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 600 ? 3 : 1;
              const spacing = 10.0;
              final width =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final (label, icon) in _reasons)
                    SizedBox(
                      width: width,
                      child: _CheckupReasonCard(
                        label: label,
                        icon: icon,
                        selected: _selectedReason == label,
                        onTap: () => setState(() {
                          _selectedReason = label;
                          _formError = null;
                          if (label != 'Keluhan saat ini') {
                            _selectedTopics.clear();
                            _selectedDuration = null;
                          }
                        }),
                      ),
                    ),
                ],
              );
            },
          ),
          if (_selectedReason == 'Keluhan saat ini') ...[
            const SizedBox(height: 24),
            const Text(
              'Apa yang Anda rasakan?',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: SehatkuColors.inkPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pilih satu atau beberapa topik yang sesuai.',
              style: TextStyle(color: SehatkuColors.inkMuted, fontSize: 12),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 9.0;
                final columns = constraints.maxWidth >= 520 ? 2 : 1;
                final width =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final topic in _topics)
                      SizedBox(
                        width: width,
                        child: FilterChip(
                          label: Text(topic),
                          selected: _selectedTopics.contains(topic),
                          onSelected: (selected) => setState(() {
                            if (selected) {
                              _selectedTopics.add(topic);
                            } else {
                              _selectedTopics.remove(topic);
                            }
                            _formError = null;
                          }),
                          showCheckmark: false,
                          avatar: Icon(
                            _selectedTopics.contains(topic)
                                ? Icons.check_circle_rounded
                                : Icons.circle_outlined,
                            size: 17,
                            color: _selectedTopics.contains(topic)
                                ? SehatkuColors.regalTeal
                                : SehatkuColors.inkSubtle,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 11.5,
                            fontWeight: _selectedTopics.contains(topic)
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: SehatkuColors.inkPrimary,
                          ),
                          backgroundColor: SehatkuColors.subtleSurface,
                          selectedColor: SehatkuColors.softTint,
                          side: BorderSide(
                            color: _selectedTopics.contains(topic)
                                ? SehatkuColors.primaryTeal
                                : SehatkuColors.mistBorder,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            const Text(
              'Sudah berapa lama dirasakan?',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: SehatkuColors.inkPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final duration in _durations)
                  ChoiceChip(
                    label: Text(duration),
                    selected: _selectedDuration == duration,
                    onSelected: (_) => setState(() {
                      _selectedDuration = duration;
                      _formError = null;
                    }),
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: _selectedDuration == duration
                          ? Colors.white
                          : SehatkuColors.inkSecondary,
                    ),
                    backgroundColor: SehatkuColors.subtleSurface,
                    selectedColor: SehatkuColors.regalTeal,
                    side: BorderSide(
                      color: _selectedDuration == duration
                          ? SehatkuColors.regalTeal
                          : SehatkuColors.mistBorder,
                    ),
                  ),
              ],
            ),
          ],
          if (_formError != null) ...[
            const SizedBox(height: 14),
            Text(
              _formError!,
              style: const TextStyle(
                color: SehatkuColors.coralAlert,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 22),
          _buildSafetyNote(),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _continue,
              style: ElevatedButton.styleFrom(
                backgroundColor: SehatkuColors.regalTeal,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: const Text(
                'Lihat Ringkasan',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    final topics = _selectedTopics.isEmpty
        ? 'Tidak ada keluhan yang dicatat'
        : _selectedTopics.join(', ');
    final duration = _selectedDuration ?? 'Tidak berlaku';

    return ExecutiveCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: SehatkuColors.softTint,
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.fact_check_rounded,
              color: SehatkuColors.regalTeal,
              size: 30,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Ringkasan pemeriksaan',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: SehatkuColors.inkPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Berikut catatan dari jawaban Anda. Ini bukan diagnosis medis.',
            style: TextStyle(color: SehatkuColors.inkMuted, fontSize: 13),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: SehatkuColors.subtleSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: SehatkuColors.mistBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CheckupSummaryRow(
                  label: 'Tujuan pemeriksaan',
                  value: _selectedReason ?? '-',
                ),
                const Divider(height: 22),
                _CheckupSummaryRow(label: 'Keluhan/topik', value: topics),
                const Divider(height: 22),
                _CheckupSummaryRow(label: 'Durasi keluhan', value: duration),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildSafetyNote(),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: widget.onBookAppointment,
              icon: const Icon(Icons.calendar_month_rounded, size: 19),
              label: const Text(
                'Buat janji dengan dokter',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: SehatkuColors.regalTeal,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: widget.onBack,
              style: OutlinedButton.styleFrom(
                foregroundColor: SehatkuColors.regalTeal,
                side: const BorderSide(color: SehatkuColors.strongBorder),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: const Text(
                'Kembali ke beranda',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyNote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SehatkuColors.goldSurface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: SehatkuColors.champagneGold.withValues(alpha: 0.25),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: SehatkuColors.champagneGold,
            size: 19,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Pemeriksaan ini hanya membantu merangkum informasi, bukan mendiagnosis atau menggantikan tenaga kesehatan. Jika ini keadaan darurat, segera hubungi layanan darurat setempat.',
              style: TextStyle(
                color: Color(0xFF795C2D),
                fontSize: 11.5,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckupReasonCard extends StatelessWidget {
  const _CheckupReasonCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = selected
        ? SehatkuColors.regalTeal
        : SehatkuColors.inkSecondary;

    return Material(
      color: selected ? SehatkuColors.softTint : SehatkuColors.subtleSurface,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          constraints: const BoxConstraints(minHeight: 70),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: selected
                  ? SehatkuColors.primaryTeal
                  : SehatkuColors.mistBorder,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: accent, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: SehatkuColors.inkPrimary,
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: accent,
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckupSummaryRow extends StatelessWidget {
  const _CheckupSummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: SehatkuColors.inkMuted, fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: SehatkuColors.inkPrimary,
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _HealthBanner extends StatelessWidget {
  const _HealthBanner({
    required this.onStartCheck,
    required this.onOpenHistory,
  });

  final VoidCallback onStartCheck;
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 430;
        return Container(
          constraints: BoxConstraints(minHeight: compact ? 205 : 190),
          padding: EdgeInsets.fromLTRB(
            compact ? 20 : 26,
            20,
            compact ? 16 : 22,
            20,
          ),
          decoration: BoxDecoration(
            gradient: SehatkuColors.cardHeroGradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: SehatkuColors.elevatedShadow,
          ),
          child: Stack(
            children: [
              const Positioned(
                right: -30,
                top: -40,
                child: AmbientGlow(size: 180, opacity: 0.18),
              ),
              Row(
                children: [
                  Expanded(
                    flex: 7,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'ASESMEN MANDIRI',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 11),
                        Text(
                          'Cek kesehatan Anda\nsecara rutin & terukur',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: compact ? 18 : 22,
                            height: 1.22,
                            letterSpacing: -0.3,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Evaluasi gejala dalam 60 detik sebelum konsultasi dokter.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            ElevatedButton(
                              onPressed: onStartCheck,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: SehatkuColors.deepForest,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 11,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                              ),
                              child: const Text(
                                'Mulai Pemeriksaan',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            if (!compact)
                              OutlinedButton(
                                onPressed: onOpenHistory,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.35),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 11,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                                child: const Text(
                                  'Skor Vital: 92',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 4,
                    child: Center(
                      child: Container(
                        width: compact ? 86 : 122,
                        height: compact ? 86 : 122,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.13),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Icon(
                          Icons.health_and_safety_rounded,
                          color: Colors.white,
                          size: compact ? 50 : 72,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ExecutiveCard(
      onTap: onTap,
      padding: const EdgeInsets.all(15),
      borderRadius: 18,
      child: SizedBox(
        height: 108,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const Icon(
                  Icons.north_east_rounded,
                  size: 15,
                  color: SehatkuColors.inkSubtle,
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: SehatkuColors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: SehatkuColors.inkMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

const _healthNotifications = [
  _HealthNotification(
    id: 1,
    title: 'Pengingat janji konsultasi',
    message:
        'Konsultasi dengan dr. Maya Putri dijadwalkan hari ini pukul 09:30.',
    time: 'Hari ini • 08:00',
    category: 'Janji temu',
    icon: Icons.calendar_month_rounded,
    color: SehatkuColors.primaryTeal,
    background: SehatkuColors.softTint,
  ),
  _HealthNotification(
    id: 2,
    title: 'Janji temu dikonfirmasi',
    message:
        'Janji konsultasi Anda telah dikonfirmasi. Siapkan pertanyaan untuk dokter.',
    time: 'Kemarin • 15:42',
    category: 'Janji temu',
    icon: Icons.event_available_rounded,
    color: SehatkuColors.skyCerulean,
    background: SehatkuColors.skySurface,
  ),
  _HealthNotification(
    id: 3,
    title: 'Tips kesehatan baru',
    message:
        'Baca panduan sederhana menjaga kualitas tidur dan rutinitas istirahat.',
    time: 'Kemarin • 09:15',
    category: 'Artikel',
    icon: Icons.menu_book_rounded,
    color: SehatkuColors.royalIndigo,
    background: SehatkuColors.indigoSurface,
  ),
  _HealthNotification(
    id: 4,
    title: 'Jangan lupa jaga hidrasi',
    message:
        'Luangkan waktu untuk minum air putih secara berkala sepanjang hari.',
    time: '1 Desember • 10:30',
    category: 'Kesehatan',
    icon: Icons.water_drop_rounded,
    color: SehatkuColors.skyCerulean,
    background: SehatkuColors.skySurface,
  ),
];

class _HealthNotification {
  const _HealthNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.category,
    required this.icon,
    required this.color,
    required this.background,
  });

  final int id;
  final String title;
  final String message;
  final String time;
  final String category;
  final IconData icon;
  final Color color;
  final Color background;
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({
    super.key,
    required this.onProfileTap,
    required this.readNotificationIds,
    required this.onNotificationRead,
    required this.onReadAll,
    required this.onBack,
  });

  final VoidCallback onProfileTap;
  final Set<int> readNotificationIds;
  final ValueChanged<int> onNotificationRead;
  final VoidCallback onReadAll;
  final VoidCallback onBack;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _showUnreadOnly = false;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final unreadCount = _healthNotifications
        .where(
          (notification) =>
              !widget.readNotificationIds.contains(notification.id),
        )
        .length;
    final visibleNotifications = _healthNotifications
        .where(
          (notification) =>
              !_showUnreadOnly ||
              !widget.readNotificationIds.contains(notification.id),
        )
        .toList();

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isWide ? 36 : 20, 20, isWide ? 36 : 20, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: widget.onBack,
                    tooltip: 'Kembali ke beranda',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: SehatkuColors.mistBorder),
                    ),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Notifikasi',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: SehatkuColors.inkPrimary,
                      ),
                    ),
                  ),
                  SehatkuProfileAvatar(onTap: widget.onProfileTap),
                ],
              ),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: SehatkuColors.executiveGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: SehatkuColors.elevatedShadow,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.notifications_active_rounded,
                        color: Colors.white,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            unreadCount == 0
                                ? 'Semua sudah diperiksa'
                                : '$unreadCount pemberitahuan belum dibaca',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Info janji temu, pengingat obat, dan kabar kesehatan Anda',
                            style: TextStyle(
                              color: Color(0xFFE8FFFB),
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Pemberitahuan terbaru',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: SehatkuColors.inkPrimary,
                      ),
                    ),
                  ),
                  if (unreadCount > 0)
                    IconButton(
                      onPressed: widget.onReadAll,
                      tooltip: 'Tandai semua dibaca',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: SehatkuColors.regalTeal,
                        side: const BorderSide(color: SehatkuColors.mistBorder),
                      ),
                      icon: const Icon(Icons.done_all_rounded, size: 19),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _filterChip('Semua', showUnreadOnly: false),
                    const SizedBox(width: 8),
                    _filterChip(
                      unreadCount > 0
                          ? 'Belum dibaca ($unreadCount)'
                          : 'Belum dibaca',
                      showUnreadOnly: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (visibleNotifications.isEmpty)
                _buildEmptyState()
              else
                ...visibleNotifications.map(
                  (notification) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _NotificationCard(
                      notification: notification,
                      isRead: widget.readNotificationIds.contains(
                        notification.id,
                      ),
                      onTap: () => widget.onNotificationRead(notification.id),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String label, {required bool showUnreadOnly}) {
    final selected = _showUnreadOnly == showUnreadOnly;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => setState(() => _showUnreadOnly = showUnreadOnly),
      labelStyle: TextStyle(
        color: selected ? Colors.white : SehatkuColors.inkSecondary,
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
      ),
      backgroundColor: Colors.white,
      selectedColor: SehatkuColors.regalTeal,
      side: BorderSide(
        color: selected ? SehatkuColors.regalTeal : SehatkuColors.mistBorder,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _buildEmptyState() {
    return ExecutiveCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 38),
      child: const SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 40,
              color: SehatkuColors.inkSubtle,
            ),
            SizedBox(height: 10),
            Text(
              'Tidak ada notifikasi baru',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: SehatkuColors.inkPrimary,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Pemberitahuan yang belum dibaca akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: SehatkuColors.inkMuted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.isRead,
    required this.onTap,
  });

  final _HealthNotification notification;
  final bool isRead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ExecutiveCard(
      onTap: onTap,
      padding: const EdgeInsets.all(15),
      borderRadius: 16,
      color: isRead ? Colors.white : const Color(0xFFFAFEFD),
      borderColor: isRead
          ? SehatkuColors.mistBorder
          : SehatkuColors.strongBorder,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: notification.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              notification.icon,
              color: notification.color,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: SehatkuColors.inkPrimary,
                          fontWeight: isRead
                              ? FontWeight.w600
                              : FontWeight.w800,
                        ),
                      ),
                    ),
                    if (!isRead) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: SehatkuColors.primaryTeal,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  notification.message,
                  style: const TextStyle(
                    color: SehatkuColors.inkSecondary,
                    fontSize: 11.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      notification.category,
                      style: TextStyle(
                        color: notification.color,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '•',
                      style: TextStyle(
                        color: SehatkuColors.inkSubtle,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        notification.time,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: SehatkuColors.inkMuted,
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.onSignOut,
    required this.initialName,
    required this.initialEmail,
    this.onProfileUpdated,
    this.onOpenHistory,
  });

  final VoidCallback onSignOut;
  final String initialName;
  final String initialEmail;
  final void Function(String name, String email)? onProfileUpdated;
  final VoidCallback? onOpenHistory;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late String _name;
  String _email = 'rina.amelia@email.com';
  String _phone = '+62 812-3456-7890';
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _name = widget.initialName;
    _email = widget.initialEmail;
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isWide ? 36 : 20, 20, isWide ? 36 : 20, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (!isWide) const SehatkuBrand(compact: true),
                  if (!isWide) const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Profil saya',
                      style: TextStyle(
                        fontSize: isWide ? 24 : 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: SehatkuColors.inkPrimary,
                      ),
                    ),
                  ),
                  if (!isWide)
                    SehatkuProfileAvatar(
                      onTap: _editProfile,
                      radius: 21,
                      tooltip: 'Edit profil',
                    ),
                ],
              ),
              const SizedBox(height: 22),
              _buildIdentityCard(),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final useColumns = constraints.maxWidth >= 760;
                  final columnWidth = useColumns
                      ? (constraints.maxWidth - 18) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 18,
                    runSpacing: 18,
                    children: [
                      SizedBox(
                        width: columnWidth,
                        child: _buildPersonalInformation(),
                      ),
                      SizedBox(
                        width: columnWidth,
                        child: _buildAccountSettings(),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIdentityCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: SehatkuColors.luxuryIdentityGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: SehatkuColors.elevatedShadow,
      ),
      child: Stack(
        children: [
          const Positioned(
            right: -30,
            top: -30,
            child: AmbientGlow(size: 160, opacity: 0.14),
          ),
          Column(
            children: [
              Row(
                children: [
                  Material(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      onTap: _editProfile,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.28),
                          ),
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          size: 38,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white.withValues(alpha: 0.82),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.workspace_premium_rounded,
                                size: 13,
                                color: SehatkuColors.mintGlow,
                              ),
                              SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'Pasien Prioritas',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: _editProfile,
                    tooltip: 'Edit profil',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: SehatkuColors.deepForest,
                    ),
                    icon: const Icon(Icons.edit_rounded, size: 19),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: _MedicalQuickBadge(
                        label: 'Gol. Darah',
                        value: 'O+',
                      ),
                    ),
                    Expanded(
                      child: _MedicalQuickBadge(
                        label: 'TB / BB',
                        value: '163/54',
                      ),
                    ),
                    Expanded(
                      child: _MedicalQuickBadge(
                        label: 'Alergi',
                        value: 'Tidak',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInformation() {
    return _ProfileSection(
      title: 'Informasi Pribadi',
      trailing: TextButton.icon(
        onPressed: _editProfile,
        icon: const Icon(Icons.edit_rounded, size: 15),
        label: const Text('Ubah'),
        style: TextButton.styleFrom(
          foregroundColor: SehatkuColors.primaryTeal,
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
        ),
      ),
      child: Column(
        children: [
          _ProfileInfoRow(
            icon: Icons.mail_outline_rounded,
            label: 'Email',
            value: _email,
          ),
          const Divider(height: 22),
          _ProfileInfoRow(
            icon: Icons.phone_outlined,
            label: 'Nomor telepon',
            value: _phone,
          ),
          const Divider(height: 22),
          const _ProfileInfoRow(
            icon: Icons.cake_outlined,
            label: 'Tanggal lahir',
            value: '14 Mei 1998',
          ),
          const Divider(height: 22),
          const _ProfileInfoRow(
            icon: Icons.wc_rounded,
            label: 'Jenis kelamin',
            value: 'Perempuan',
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSettings() {
    return _ProfileSection(
      title: 'Pengaturan Akun',
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.notifications_none_rounded,
                size: 20,
                color: SehatkuColors.primaryTeal,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notifikasi',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: SehatkuColors.inkPrimary,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Pengingat janji dan kabar kesehatan',
                      style: TextStyle(
                        fontSize: 11,
                        color: SehatkuColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _notificationsEnabled,
                activeThumbColor: SehatkuColors.primaryTeal,
                onChanged: (value) =>
                    setState(() => _notificationsEnabled = value),
              ),
            ],
          ),
          if (widget.onOpenHistory != null) ...[
            const Divider(height: 18),
            _ProfileActionRow(
              icon: Icons.monitor_heart_outlined,
              title: 'Arsip Rekam Medis & Kalkulator BMI',
              onTap: widget.onOpenHistory!,
            ),
          ],
          const Divider(height: 18),
          _ProfileActionRow(
            icon: Icons.lock_outline_rounded,
            title: 'Privasi dan keamanan',
            onTap: () => _showMessage(
              'Enkripsi data rekam medis aktif dan terlindungi',
            ),
          ),
          const Divider(height: 18),
          _ProfileActionRow(
            icon: Icons.help_outline_rounded,
            title: 'Pusat bantuan',
            onTap: () => _showMessage(
              'Concierge medis Sehatku siap melayani 24/7',
            ),
          ),
          const Divider(height: 18),
          _ProfileActionRow(
            icon: Icons.logout_rounded,
            title: 'Keluar dari akun',
            color: SehatkuColors.coralAlert,
            onTap: _confirmSignOut,
          ),
        ],
      ),
    );
  }

  Future<void> _editProfile() {
    return showDialog<void>(
      context: context,
      builder: (_) => _EditProfileDialog(
        name: _name,
        email: _email,
        phone: _phone,
        onSave: (name, email, phone) {
          if (name.isEmpty || email.isEmpty) {
            _showMessage('Nama dan email harus diisi');
            return false;
          }
          setState(() {
            _name = name;
            _email = email;
            _phone = phone;
          });
          widget.onProfileUpdated?.call(name, email);
          return true;
        },
      ),
    );
  }

  Future<void> _confirmSignOut() async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Anda akan kembali ke halaman masuk.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: SehatkuColors.coralAlert,
              foregroundColor: Colors.white,
            ),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
    if (shouldSignOut == true && mounted) {
      widget.onSignOut();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class _MedicalQuickBadge extends StatelessWidget {
  const _MedicalQuickBadge({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.72),
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({
    required this.name,
    required this.email,
    required this.phone,
    required this.onSave,
  });

  final String name;
  final String email;
  final String phone;
  final bool Function(String name, String email, String phone) onSave;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _emailController = TextEditingController(text: widget.email);
    _phoneController = TextEditingController(text: widget.phone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Ubah profil',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama lengkap'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Nomor telepon'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            final saved = widget.onSave(
              _nameController.text.trim(),
              _emailController.text.trim(),
              _phoneController.text.trim(),
            );
            if (saved) {
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: SehatkuColors.regalTeal,
            foregroundColor: Colors.white,
          ),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ExecutiveCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: SehatkuColors.inkPrimary,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: SehatkuColors.softTint,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: SehatkuColors.regalTeal),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: SehatkuColors.inkMuted,
                  fontSize: 10.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value.isEmpty ? 'Belum ditambahkan' : value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: SehatkuColors.inkPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileActionRow extends StatelessWidget {
  const _ProfileActionRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.color = SehatkuColors.inkSecondary,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 19, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: color,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 19,
              color: SehatkuColors.inkSubtle,
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthArticle {
  const _HealthArticle({
    required this.title,
    required this.category,
    required this.readTime,
    required this.summary,
    required this.icon,
    required this.color,
    required this.background,
    required this.content,
  });

  final String title;
  final String category;
  final String readTime;
  final String summary;
  final IconData icon;
  final Color color;
  final Color background;
  final List<String> content;
}

class ArticlesPage extends StatefulWidget {
  const ArticlesPage({
    super.key,
    required this.onProfileTap,
    this.bookmarkedTitles = const {},
    this.onToggleBookmark,
  });

  final VoidCallback onProfileTap;
  final Set<String> bookmarkedTitles;
  final ValueChanged<String>? onToggleBookmark;

  @override
  State<ArticlesPage> createState() => _ArticlesPageState();
}

class _ArticlesPageState extends State<ArticlesPage> {
  static const _categories = [
    'Semua',
    'Nutrisi',
    'Gaya Hidup',
    'Kesehatan Mental',
    'Pencegahan',
    'Tersimpan',
  ];

  static const _articles = [
    _HealthArticle(
      title: '7 Cara Menjaga Imun Tubuh',
      category: 'Gaya Hidup',
      readTime: '5 menit baca',
      summary: 'Kebiasaan sederhana untuk membantu menjaga daya tahan tubuh.',
      icon: Icons.local_florist_rounded,
      color: Color(0xFF5D9338),
      background: Color(0xFFEAF5D7),
      content: [
        'Sistem imun bekerja setiap hari untuk melindungi tubuh. Kebiasaan sehari-hari yang konsisten dapat membantu mendukung fungsi tubuh secara umum.',
        'Pilih makanan beragam seperti sayur, buah, sumber protein, dan biji-bijian. Cukupi kebutuhan cairan dan usahakan tidur yang teratur.',
        'Aktivitas fisik ringan, menjaga kebersihan tangan, serta meluangkan waktu untuk beristirahat juga merupakan bagian dari pola hidup sehat.',
        'Setiap orang memiliki kebutuhan yang berbeda. Konsultasikan dengan tenaga kesehatan jika Anda memiliki kondisi khusus atau keluhan yang menetap.',
      ],
    ),
    _HealthArticle(
      title: 'Pentingnya Tidur Berkualitas',
      category: 'Gaya Hidup',
      readTime: '4 menit baca',
      summary: 'Kenali rutinitas malam yang membantu tubuh beristirahat.',
      icon: Icons.bedtime_rounded,
      color: SehatkuColors.royalIndigo,
      background: SehatkuColors.indigoSurface,
      content: [
        'Tidur memberi kesempatan bagi tubuh dan pikiran untuk beristirahat. Jadwal tidur dan bangun yang konsisten dapat membantu membentuk rutinitas yang baik.',
        'Coba kurangi paparan layar menjelang tidur, buat kamar terasa nyaman, dan hindari minuman berkafein terlalu dekat dengan waktu istirahat.',
        'Bila masalah tidur berlangsung lama atau mengganggu kegiatan sehari-hari, bicarakan dengan tenaga kesehatan untuk mendapatkan saran yang sesuai.',
      ],
    ),
    _HealthArticle(
      title: 'Isi Piring Sehat Sehari-hari',
      category: 'Nutrisi',
      readTime: '6 menit baca',
      summary: 'Panduan praktis menyusun menu yang beragam dan seimbang.',
      icon: Icons.restaurant_rounded,
      color: SehatkuColors.champagneGold,
      background: SehatkuColors.goldSurface,
      content: [
        'Pola makan seimbang tidak harus rumit. Usahakan menu harian terdiri dari beragam bahan pangan dan sesuaikan dengan kebutuhan serta kebiasaan Anda.',
        'Tambahkan sayur dan buah, pilih sumber protein yang bervariasi, dan sertakan makanan pokok secukupnya. Air putih dapat menjadi pilihan utama untuk memenuhi kebutuhan cairan.',
        'Kebutuhan gizi dapat berbeda pada setiap orang. Ahli gizi atau tenaga kesehatan dapat membantu menyusun pilihan yang sesuai kondisi Anda.',
      ],
    ),
    _HealthArticle(
      title: 'Mulai Aktif Bergerak',
      category: 'Gaya Hidup',
      readTime: '3 menit baca',
      summary: 'Ide aktivitas ringan untuk disisipkan di tengah kesibukan.',
      icon: Icons.directions_walk_rounded,
      color: SehatkuColors.skyCerulean,
      background: SehatkuColors.skySurface,
      content: [
        'Bergerak secara teratur bisa dimulai dari langkah kecil. Berjalan kaki, melakukan peregangan, atau memilih tangga dapat menjadi bagian dari rutinitas harian.',
        'Pilih kegiatan yang terasa nyaman dan tingkatkan secara bertahap. Beri tubuh waktu untuk beristirahat dan gunakan perlengkapan yang sesuai.',
        'Jika Anda memiliki kondisi medis atau merasa tidak nyaman saat beraktivitas, mintalah saran tenaga kesehatan sebelum mengubah rutinitas olahraga.',
      ],
    ),
    _HealthArticle(
      title: 'Merawat Kesehatan Mental',
      category: 'Kesehatan Mental',
      readTime: '5 menit baca',
      summary: 'Langkah kecil menjaga kesejahteraan emosional sehari-hari.',
      icon: Icons.spa_rounded,
      color: SehatkuColors.amethyst,
      background: SehatkuColors.amethystSurface,
      content: [
        'Kesehatan mental merupakan bagian penting dari kesehatan secara menyeluruh. Mengenali perasaan dan memberi jeda untuk beristirahat dapat membantu kita memahami kebutuhan diri.',
        'Cobalah berbagi cerita dengan orang yang dipercaya, menjaga rutinitas yang terasa menenangkan, dan menetapkan batas yang sehat untuk pekerjaan maupun aktivitas.',
        'Mencari bantuan profesional adalah langkah yang wajar. Hubungi psikolog, psikiater, atau layanan kesehatan jika perasaan berat mengganggu keseharian.',
      ],
    ),
    _HealthArticle(
      title: 'Pemeriksaan Kesehatan Rutin',
      category: 'Pencegahan',
      readTime: '4 menit baca',
      summary:
          'Mengapa pemeriksaan berkala dapat membantu mengenali kondisi tubuh.',
      icon: Icons.health_and_safety_rounded,
      color: SehatkuColors.primaryTeal,
      background: SehatkuColors.softTint,
      content: [
        'Pemeriksaan kesehatan dapat membantu Anda dan tenaga kesehatan memahami kondisi tubuh serta membicarakan langkah perawatan yang sesuai.',
        'Jenis dan waktu pemeriksaan yang dibutuhkan berbeda berdasarkan usia, riwayat kesehatan, dan faktor risiko. Catat pertanyaan atau keluhan sebelum berkonsultasi.',
        'Informasi dalam artikel ini bersifat umum dan tidak menggantikan pemeriksaan atau saran langsung dari tenaga kesehatan.',
      ],
    ),
  ];

  final _searchController = TextEditingController();
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  _HealthArticle? _openedArticle;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isWide ? 36 : 20, 20, isWide ? 36 : 20, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: _openedArticle == null
              ? _buildArticleList(isWide)
              : _buildArticleDetail(_openedArticle!, isWide),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isWide, {required bool detail}) {
    return Row(
      children: [
        if (!isWide && !detail) const SehatkuBrand(compact: true),
        if (detail)
          IconButton(
            onPressed: () => setState(() => _openedArticle = null),
            tooltip: 'Kembali ke artikel',
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: SehatkuColors.mistBorder),
            ),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        if ((!isWide && !detail) || detail) const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                detail ? 'Bacaan Kesehatan' : 'Artikel Kesehatan',
                style: TextStyle(
                  color: isWide || detail
                      ? SehatkuColors.inkPrimary
                      : SehatkuColors.inkMuted,
                  fontSize: isWide || detail ? 23 : 11.5,
                  fontWeight: isWide || detail
                      ? FontWeight.w800
                      : FontWeight.w600,
                ),
              ),
              if (!detail && !isWide)
                const Text(
                  'Temukan informasi untuk hidup lebih sehat',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: SehatkuColors.inkPrimary,
                  ),
                ),
            ],
          ),
        ),
        if (detail && widget.onToggleBookmark != null && _openedArticle != null)
          IconButton(
            onPressed: () => widget.onToggleBookmark!(_openedArticle!.title),
            tooltip: 'Simpan artikel',
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: SehatkuColors.mistBorder),
            ),
            icon: Icon(
              widget.bookmarkedTitles.contains(_openedArticle!.title)
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: SehatkuColors.regalTeal,
            ),
          ),
        if (!isWide) ...[
          const SizedBox(width: 8),
          SehatkuProfileAvatar(onTap: widget.onProfileTap, radius: 21),
        ],
      ],
    );
  }

  Widget _buildArticleList(bool isWide) {
    final filteredArticles = _articles.where((article) {
      final matchesCategory = _selectedCategory == 'Semua'
          ? true
          : _selectedCategory == 'Tersimpan'
          ? widget.bookmarkedTitles.contains(article.title)
          : article.category == _selectedCategory;
      final query = _searchQuery.trim().toLowerCase();
      final matchesQuery =
          query.isEmpty ||
          article.title.toLowerCase().contains(query) ||
          article.summary.toLowerCase().contains(query) ||
          article.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(isWide, detail: false),
        const SizedBox(height: 22),
        _buildSearchField(),
        const SizedBox(height: 20),
        _buildFeaturedArticle(isWide),
        const SizedBox(height: 24),
        const Text(
          'Jelajahi berdasarkan topik',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: SehatkuColors.inkPrimary,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = _categories[index];
              final selected = category == _selectedCategory;
              return ChoiceChip(
                label: Text(category),
                selected: selected,
                onSelected: (_) => setState(() => _selectedCategory = category),
                showCheckmark: false,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : SehatkuColors.inkSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                backgroundColor: Colors.white,
                selectedColor: SehatkuColors.regalTeal,
                side: BorderSide(
                  color: selected
                      ? SehatkuColors.regalTeal
                      : SehatkuColors.mistBorder,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Artikel terbaru',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: SehatkuColors.inkPrimary,
                ),
              ),
            ),
            Text(
              '${filteredArticles.length} artikel',
              style: const TextStyle(
                color: SehatkuColors.inkMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (filteredArticles.isEmpty)
          _buildEmptyState()
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900
                  ? 3
                  : constraints.maxWidth >= 560
                  ? 2
                  : 1;
              const spacing = 14.0;
              final itemWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final article in filteredArticles)
                    SizedBox(
                      width: itemWidth,
                      child: _ArticleCard(
                        article: article,
                        compact: columns == 1,
                        bookmarked: widget.bookmarkedTitles.contains(
                          article.title,
                        ),
                        onTap: () => setState(() => _openedArticle = article),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SehatkuColors.mistBorder),
        boxShadow: SehatkuColors.softShadow,
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: SehatkuColors.inkMuted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: const InputDecoration(
                hintText: 'Cari artikel kesehatan',
                hintStyle: TextStyle(
                  color: SehatkuColors.inkSubtle,
                  fontSize: 13,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (_searchQuery.isNotEmpty)
            IconButton(
              onPressed: () {
                _searchController.clear();
                setState(() => _searchQuery = '');
              },
              tooltip: 'Hapus pencarian',
              icon: const Icon(Icons.close_rounded, size: 18),
            ),
        ],
      ),
    );
  }

  Widget _buildFeaturedArticle(bool isWide) {
    final article = _articles.first;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: () => setState(() => _openedArticle = article),
        borderRadius: BorderRadius.circular(24),
        child: Container(
          constraints: const BoxConstraints(minHeight: 176),
          padding: EdgeInsets.all(isWide ? 26 : 20),
          decoration: BoxDecoration(
            gradient: SehatkuColors.executiveGradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: SehatkuColors.elevatedShadow,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'PILIHAN EDITOR',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      article.title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isWide ? 23 : 19,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      article.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFE8FFFB),
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            'Baca artikel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 13,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: Center(
                  child: Container(
                    width: isWide ? 116 : 82,
                    height: isWide ? 116 : 82,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.health_and_safety_rounded,
                      color: Colors.white,
                      size: 52,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ExecutiveCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: const SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Icon(
              Icons.article_outlined,
              size: 38,
              color: SehatkuColors.inkSubtle,
            ),
            SizedBox(height: 10),
            Text(
              'Artikel tidak ditemukan',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: SehatkuColors.inkPrimary,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Coba kata kunci atau topik yang berbeda.',
              textAlign: TextAlign.center,
              style: TextStyle(color: SehatkuColors.inkMuted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArticleDetail(_HealthArticle article, bool isWide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(isWide, detail: true),
        const SizedBox(height: 22),
        ExecutiveCard(
          padding: EdgeInsets.all(isWide ? 32 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                height: isWide ? 220 : 165,
                decoration: BoxDecoration(
                  color: article.background,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  article.icon,
                  color: article.color,
                  size: isWide ? 96 : 72,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: article.background,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      article.category,
                      style: TextStyle(
                        color: article.color,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.schedule_rounded,
                    size: 15,
                    color: SehatkuColors.inkMuted,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    article.readTime,
                    style: const TextStyle(
                      color: SehatkuColors.inkMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                article.title,
                style: TextStyle(
                  fontSize: isWide ? 30 : 24,
                  height: 1.2,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  color: SehatkuColors.inkPrimary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                article.summary,
                style: const TextStyle(
                  color: SehatkuColors.inkPrimary,
                  fontSize: 15,
                  height: 1.6,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Divider(height: 28),
              for (final paragraph in article.content) ...[
                Text(
                  paragraph,
                  style: const TextStyle(
                    color: SehatkuColors.inkSecondary,
                    fontSize: 14,
                    height: 1.75,
                  ),
                ),
                const SizedBox(height: 14),
              ],
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: SehatkuColors.softTint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Text(
                  'Informasi ini bersifat edukatif dan tidak menggantikan diagnosis atau saran dari tenaga kesehatan.',
                  style: TextStyle(
                    color: SehatkuColors.regalTeal,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({
    required this.article,
    required this.compact,
    required this.bookmarked,
    required this.onTap,
  });

  final _HealthArticle article;
  final bool compact;
  final bool bookmarked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ExecutiveCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      child: Row(
        children: [
          Container(
            width: compact ? 62 : 56,
            height: compact ? 62 : 56,
            decoration: BoxDecoration(
              color: article.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(article.icon, color: article.color, size: 28),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        article.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: article.color,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (bookmarked)
                      const Icon(
                        Icons.bookmark_rounded,
                        size: 14,
                        color: SehatkuColors.primaryTeal,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  article.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: SehatkuColors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  article.readTime,
                  style: const TextStyle(
                    color: SehatkuColors.inkMuted,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.chevron_right_rounded,
            color: SehatkuColors.inkSubtle,
          ),
        ],
      ),
    );
  }
}

class _ArticleList extends StatelessWidget {
  const _ArticleList({required this.onOpenArticles});

  final VoidCallback onOpenArticles;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _article(
          Icons.local_florist_rounded,
          const Color(0xFFEAF5D7),
          const Color(0xFF5D9338),
          '7 Cara Menjaga Imun Tubuh',
          'Gaya hidup • 5 menit baca',
        ),
        const SizedBox(height: 12),
        _article(
          Icons.bedtime_rounded,
          SehatkuColors.indigoSurface,
          SehatkuColors.royalIndigo,
          'Pentingnya Tidur Berkualitas',
          'Pola hidup • 4 menit baca',
        ),
      ],
    );
  }

  Widget _article(
    IconData icon,
    Color background,
    Color iconColor,
    String title,
    String subtitle,
  ) {
    return ExecutiveCard(
      onTap: onOpenArticles,
      padding: const EdgeInsets.all(12),
      borderRadius: 16,
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: iconColor, size: 30),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: SehatkuColors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SehatkuColors.inkMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: SehatkuColors.inkSubtle,
          ),
        ],
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.onProfileTap,
    required this.onOpenHistory,
    required this.onOpenAppointments,
  });

  final VoidCallback onProfileTap;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenAppointments;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Statistik Kesehatan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: SehatkuColors.inkPrimary,
                ),
              ),
            ),
            TextButton(
              onPressed: onOpenHistory,
              style: TextButton.styleFrom(
                foregroundColor: SehatkuColors.primaryTeal,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Detail',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ExecutiveCard(
          onTap: onOpenHistory,
          padding: const EdgeInsets.all(18),
          child: const Column(
            children: [
              _HealthMetric(
                icon: Icons.favorite_rounded,
                title: 'Detak Jantung',
                value: '72',
                unit: 'bpm',
                badge: 'Normal',
                color: Color(0xFFE56B6F),
              ),
              Divider(height: 26),
              _HealthMetric(
                icon: Icons.water_drop_rounded,
                title: 'Tekanan Darah',
                value: '118/78',
                unit: 'mmHg',
                badge: 'Optimal',
                color: SehatkuColors.skyCerulean,
              ),
              Divider(height: 26),
              _HealthMetric(
                icon: Icons.monitor_weight_rounded,
                title: 'Berat Badan',
                value: '54',
                unit: 'kg',
                badge: 'Ideal',
                color: SehatkuColors.primaryTeal,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Janji Mendatang',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: SehatkuColors.inkPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ExecutiveCard(
          onTap: onOpenAppointments,
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                children: [
                  SehatkuProfileAvatar(onTap: onProfileTap, radius: 23),
                  const SizedBox(width: 11),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'dr. Maya Putri',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: SehatkuColors.inkPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Dokter Umum • Klinik Utama',
                          style: TextStyle(
                            color: SehatkuColors.inkMuted,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: SehatkuColors.softTint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Aktif',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: SehatkuColors.primaryTeal,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: SehatkuColors.subtleSurface,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: SehatkuColors.mistBorder),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 15,
                      color: SehatkuColors.primaryTeal,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Rabu, 2 Desember',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: SehatkuColors.inkPrimary,
                        ),
                      ),
                    ),
                    SizedBox(width: 6),
                    Text(
                      '09:30 WIB',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: SehatkuColors.regalTeal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HealthMetric extends StatelessWidget {
  const _HealthMetric({
    required this.icon,
    required this.title,
    required this.value,
    required this.unit,
    required this.badge,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String value;
  final String unit;
  final String badge;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: SehatkuColors.inkMuted,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 3),
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    color: SehatkuColors.inkPrimary,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                  ),
                  children: [
                    TextSpan(text: value),
                    TextSpan(
                      text: ' $unit',
                      style: const TextStyle(
                        color: SehatkuColors.inkMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            badge,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
