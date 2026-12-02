import 'package:flutter/material.dart';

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
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF15A89A)),
        scaffoldBackgroundColor: const Color(0xFFF7FAF9),
        fontFamily: 'Roboto',
      ),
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
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isWide ? 1000 : 460),
              child: isWide
                  ? Row(
                      children: [
                        const Expanded(child: _AuthWelcomePanel()),
                        const SizedBox(width: 48),
                        Expanded(child: _buildFormCard()),
                      ],
                    )
                  : _buildFormCard(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8EFED)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C173B35),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (MediaQuery.sizeOf(context).width < 900) ...[
              const _Brand(),
              const SizedBox(height: 24),
            ],
            Text(
              _isRegisterMode ? 'Buat akun Sehatku' : 'Selamat datang kembali',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: Color(0xFF263B36),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              _isRegisterMode
                  ? 'Daftar untuk mulai menjaga kesehatan Anda.'
                  : 'Masuk untuk melanjutkan ke akun kesehatan Anda.',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF7D918C),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 22),
            if (_isRegisterMode) ...[
              _buildInput(
                controller: _nameController,
                label: 'Nama lengkap',
                hint: 'Masukkan nama Anda',
                icon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama lengkap wajib diisi'
                    : null,
              ),
              const SizedBox(height: 14),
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
            const SizedBox(height: 14),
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
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0EF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _authError!,
                  style: const TextStyle(
                    color: Color(0xFFB34343),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF168E82),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                child: Text(
                  _isRegisterMode ? 'Daftar' : 'Masuk',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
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
                      color: Color(0xFF718780),
                      fontSize: 12,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _switchMode(!_isRegisterMode),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF168E82),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      _isRegisterMode ? 'Masuk' : 'Daftar',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Demo frontend: akun hanya tersimpan selama aplikasi berjalan. '
              'Autentikasi aman memerlukan backend.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF91A09D),
                fontSize: 10,
                height: 1.4,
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
            color: Color(0xFF435750),
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          obscureText: obscureText,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 19, color: const Color(0xFF91A09D)),
            suffixIcon: suffix,
            filled: true,
            fillColor: const Color(0xFFFAFCFB),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: const BorderSide(color: Color(0xFFE4ECE9)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: const BorderSide(color: Color(0xFFE4ECE9)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: const BorderSide(color: Color(0xFF168E82)),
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
      constraints: const BoxConstraints(minHeight: 420),
      padding: const EdgeInsets.all(34),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF138F84), Color(0xFF20B6A5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _Brand(),
          SizedBox(height: 42),
          Icon(Icons.health_and_safety_rounded, size: 76, color: Colors.white),
          SizedBox(height: 22),
          Text(
            'Kesehatan Anda,\nprioritas kami.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              height: 1.2,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Temukan informasi kesehatan dan kelola janji konsultasi Anda dalam satu tempat.',
            style: TextStyle(
              color: Color(0xFFE8FFFB),
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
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

  bool get _hasUnreadNotifications =>
      _readNotificationIds.length < _healthNotifications.length;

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
      bottomNavigationBar: isWide ? null : _buildBottomNavigation(),
      floatingActionButton: isWide
          ? null
          : FloatingActionButton(
              onPressed: () => _showMessage(
                context,
                'Layanan darurat akan segera terhubung',
              ),
              backgroundColor: const Color(0xFFFF6B6B),
              foregroundColor: Colors.white,
              shape: const CircleBorder(),
              child: const Icon(Icons.emergency_rounded),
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
        );
      case 3:
        return ArticlesPage(onProfileTap: _openProfile);
      case 4:
        return ProfilePage(
          onSignOut: widget.onSignOut,
          initialName: widget.userName,
          initialEmail: widget.userEmail,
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

  void _openHome() {
    setState(() => _selectedIndex = 0);
  }

  void _openProfile() {
    setState(() => _selectedIndex = 4);
  }

  void _openNotifications() {
    setState(() => _selectedIndex = 5);
  }

  void _openCheckup() {
    setState(() => _selectedIndex = 6);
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
      width: 230,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Color(0xFFE8EFED))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Brand(),
          const SizedBox(height: 38),
          _navItem(Icons.home_rounded, 'Beranda', 0),
          _navItem(Icons.calendar_month_rounded, 'Janji Temu', 1),
          _navItem(Icons.monitor_heart_rounded, 'Riwayat', 2),
          _navItem(Icons.article_rounded, 'Artikel', 3),
          const Spacer(),
          _navItem(Icons.person_rounded, 'Profil', 4),
          const SizedBox(height: 12),
          Row(
            children: [
              _ProfileAvatar(onTap: _openProfile, radius: 21),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rina Amelia',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      'Pasien',
                      style: TextStyle(color: Color(0xFF8A9A96), fontSize: 12),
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
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => setState(() => _selectedIndex = index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFE8F6F3) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 21,
                color: selected
                    ? const Color(0xFF168E82)
                    : const Color(0xFF8A9A96),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? const Color(0xFF168E82)
                        : const Color(0xFF667A75),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return BottomAppBar(
      height: 80,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _bottomItem(Icons.home_rounded, 'Beranda', 0),
          _bottomItem(Icons.calendar_month_rounded, 'Janji', 1),
          const SizedBox(width: 48),
          _bottomItem(Icons.article_rounded, 'Artikel', 3),
          _bottomItem(Icons.person_rounded, 'Profil', 4),
        ],
      ),
    );
  }

  Widget _bottomItem(IconData icon, String label, int index) {
    final selected = _selectedIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedIndex = index),
      child: SizedBox(
        width: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected
                  ? const Color(0xFF168E82)
                  : const Color(0xFF9BABA7),
              size: 21,
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? const Color(0xFF168E82)
                    : const Color(0xFF9BABA7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardContent(bool isWide) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isWide ? 34 : 20, 18, isWide ? 34 : 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(isWide),
              const SizedBox(height: 24),
              if (!isWide) _buildSearch(),
              if (!isWide) const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final leftWidth = constraints.maxWidth >= 760
                      ? constraints.maxWidth * 0.64
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    children: [
                      SizedBox(
                        width: leftWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _HealthBanner(onStartCheck: _openCheckup),
                            const SizedBox(height: 24),
                            const Text(
                              'Layanan Kesehatan',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 14),
                            _buildServices(leftWidth),
                            const SizedBox(height: 26),
                            const Text(
                              'Artikel untuk Anda',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 14),
                            const _ArticleList(),
                          ],
                        ),
                      ),
                      if (constraints.maxWidth >= 760)
                        SizedBox(
                          width: constraints.maxWidth - leftWidth - 20,
                          child: _SidePanel(onProfileTap: _openProfile),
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
        if (!isWide) const _Brand(compact: true),
        if (isWide)
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat Pagi, Rina!',
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 4),
                Text(
                  'Bagaimana kesehatan Anda hari ini?',
                  style: TextStyle(color: Color(0xFF7D918C)),
                ),
              ],
            ),
          ),
        if (isWide) SizedBox(width: 300, child: _buildSearch()),
        if (isWide) const SizedBox(width: 12),
        if (!isWide)
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat Pagi!',
                  style: TextStyle(fontSize: 12, color: Color(0xFF7D918C)),
                ),
                Text(
                  'Rina Amelia',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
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
              ),
              icon: const Icon(Icons.notifications_none_rounded),
            ),
            if (_hasUnreadNotifications)
              Positioned(
                right: 9,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF7777),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
        if (!isWide) const SizedBox(width: 8),
        if (!isWide) _ProfileAvatar(onTap: _openProfile),
      ],
    );
  }

  Widget _buildSearch() {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8EFED)),
      ),
      child: const Row(
        children: [
          Icon(Icons.search_rounded, color: Color(0xFF96A7A3)),
          SizedBox(width: 10),
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari dokter atau layanan',
                hintStyle: TextStyle(color: Color(0xFFA2B0AD), fontSize: 13),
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
          child: const _ServiceCard(
            icon: Icons.medical_services_rounded,
            title: 'Dokter Umum',
            color: Color(0xFF5DBDB2),
          ),
        ),
        SizedBox(
          width: itemWidth,
          child: const _ServiceCard(
            icon: Icons.favorite_rounded,
            title: 'Kesehatan Jantung',
            color: Color(0xFFF19B8E),
          ),
        ),
        SizedBox(
          width: itemWidth,
          child: const _ServiceCard(
            icon: Icons.psychology_rounded,
            title: 'Kesehatan Mental',
            color: Color(0xFF8DA4DE),
          ),
        ),
        SizedBox(
          width: itemWidth,
          child: const _ServiceCard(
            icon: Icons.child_care_rounded,
            title: 'Dokter Anak',
            color: Color(0xFFEAB86F),
          ),
        ),
      ],
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class AppointmentPage extends StatefulWidget {
  const AppointmentPage({
    super.key,
    required this.onProfileTap,
    required this.onNotificationsTap,
  });

  final VoidCallback onProfileTap;
  final VoidCallback onNotificationsTap;

  @override
  State<AppointmentPage> createState() => _AppointmentPageState();
}

class _AppointmentPageState extends State<AppointmentPage> {
  int _activeTab = 0;
  int _selectedDate = 2;

  final _dates = const [
    (day: 'Sen', date: '30'),
    (day: 'Sel', date: '1'),
    (day: 'Rab', date: '2'),
    (day: 'Kam', date: '3'),
    (day: 'Jum', date: '4'),
    (day: 'Sab', date: '5'),
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isWide ? 34 : 20, 18, isWide ? 34 : 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (!isWide) const _Brand(compact: true),
                  if (!isWide) const Spacer(),
                  Expanded(
                    child: Text(
                      'Janji Temu',
                      textAlign: isWide ? TextAlign.start : TextAlign.start,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onNotificationsTap,
                    tooltip: 'Notifikasi',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      minimumSize: const Size(44, 44),
                    ),
                    icon: const Icon(Icons.notifications_none_rounded),
                  ),
                  if (!isWide) const SizedBox(width: 8),
                  if (!isWide) _ProfileAvatar(onTap: widget.onProfileTap),
                ],
              ),
              const SizedBox(height: 22),
              Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE8EFED)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search_rounded, color: Color(0xFF96A7A3)),
                    SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Cari dokter atau spesialis',
                          hintStyle: TextStyle(
                            color: Color(0xFFA2B0AD),
                            fontSize: 13,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
                          color: const Color(0xFFEAF1EF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _tabButton('Mendatang', 0),
                            _tabButton('Selesai', 1),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Desember 2026',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.chevron_left_rounded),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              side: const BorderSide(color: Color(0xFFE8EFED)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.chevron_right_rounded),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              side: const BorderSide(color: Color(0xFFE8EFED)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 78,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _dates.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 9),
                          itemBuilder: (context, index) {
                            final selected = _selectedDate == index;
                            final item = _dates[index];
                            return InkWell(
                              onTap: () =>
                                  setState(() => _selectedDate = index),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: 64,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? const Color(0xFF168E82)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: selected
                                        ? const Color(0xFF168E82)
                                        : const Color(0xFFE8EFED),
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      item.day,
                                      style: TextStyle(
                                        color: selected
                                            ? const Color(0xFFDFFFF9)
                                            : const Color(0xFF91A09D),
                                        fontSize: 11,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      item.date,
                                      style: TextStyle(
                                        color: selected
                                            ? Colors.white
                                            : const Color(0xFF263B36),
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        _activeTab == 0
                            ? 'Dokter Tersedia'
                            : 'Riwayat Konsultasi',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 20,
                        runSpacing: 16,
                        children: [
                          SizedBox(
                            width: doctorWidth,
                            child: _DoctorAppointmentCard(
                              name: 'dr. Maya Putri',
                              specialty: 'Dokter Umum',
                              time: '09:30 - 10:00',
                              experience: '8 tahun pengalaman',
                              rating: '4.9',
                              completed: _activeTab == 1,
                              onProfileTap: widget.onProfileTap,
                            ),
                          ),
                          SizedBox(
                            width: doctorWidth,
                            child: _DoctorAppointmentCard(
                              name: 'dr. Arman Wijaya',
                              specialty: 'Dokter Jantung',
                              time: '11:00 - 11:30',
                              experience: '12 tahun pengalaman',
                              rating: '4.8',
                              completed: _activeTab == 1,
                              onProfileTap: widget.onProfileTap,
                            ),
                          ),
                          SizedBox(
                            width: doctorWidth,
                            child: _DoctorAppointmentCard(
                              name: 'dr. Sinta Lestari',
                              specialty: 'Psikolog Klinis',
                              time: '13:30 - 14:00',
                              experience: '6 tahun pengalaman',
                              rating: '4.9',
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
      borderRadius: BorderRadius.circular(9),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? const Color(0xFF168E82) : const Color(0xFF7D918C),
            fontSize: 12,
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
    required this.time,
    required this.experience,
    required this.rating,
    required this.completed,
    required this.onProfileTap,
  });

  final String name;
  final String specialty;
  final String time;
  final String experience;
  final String rating;
  final bool completed;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAF0EE)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F6F3),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: _ProfileAvatar(
                  onTap: onProfileTap,
                  radius: 25,
                  iconSize: 32,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      specialty,
                      style: const TextStyle(
                        color: Color(0xFF168E82),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      experience,
                      style: const TextStyle(
                        color: Color(0xFF91A09D),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5DD),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFF1AD32),
                      size: 14,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      rating,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 16,
                color: Color(0xFF168E82),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  time,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: completed
                    ? null
                    : () => _showBookingDialog(context, name),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF168E82),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFE9EFED),
                  disabledForegroundColor: const Color(0xFF91A09D),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(86, 38),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                child: Text(
                  completed ? 'Selesai' : 'Buat Janji',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showBookingDialog(BuildContext context, String doctorName) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Konfirmasi Janji'),
        content: Text(
          'Buat janji konsultasi dengan $doctorName pada waktu yang dipilih?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Janji dengan $doctorName berhasil dibuat'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF168E82),
              foregroundColor: Colors.white,
            ),
            child: const Text('Konfirmasi'),
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFF15A89A),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.favorite_rounded,
            color: Colors.white,
            size: 21,
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 10),
          const Flexible(
            child: Text(
              'Sehatku',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.onTap,
    this.radius = 22,
    this.iconSize = 21,
    this.tooltip = 'Buka profil',
  });

  final VoidCallback onTap;
  final double radius;
  final double iconSize;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0xFFE8F6F3),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: radius * 2,
            height: radius * 2,
            child: Icon(
              Icons.person_rounded,
              color: const Color(0xFF168E82),
              size: iconSize,
            ),
          ),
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
      padding: EdgeInsets.fromLTRB(isWide ? 34 : 20, 18, isWide ? 34 : 20, 32),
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
                    style: IconButton.styleFrom(backgroundColor: Colors.white),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Pemeriksaan Mandiri',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2F5F1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _showSummary ? '2 dari 2' : '1 dari 2',
                      style: const TextStyle(
                        color: Color(0xFF168E82),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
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
                  minHeight: 6,
                  backgroundColor: const Color(0xFFE5EEEB),
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF168E82)),
                ),
              ),
              const SizedBox(height: 22),
              if (_showSummary) _buildSummary() else _buildQuestions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Apa yang ingin Anda periksa?',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Pilih tujuan yang paling sesuai. Jawaban ini membantu menyiapkan ringkasan untuk Anda.',
          style: TextStyle(color: Color(0xFF718780), fontSize: 13, height: 1.5),
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 600 ? 3 : 1;
            final spacing = 10.0;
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
          const SizedBox(height: 22),
          const Text(
            'Apa yang Anda rasakan?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Pilih satu atau beberapa topik yang sesuai.',
            style: TextStyle(color: Color(0xFF718780), fontSize: 12),
          ),
          const SizedBox(height: 10),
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
                              ? const Color(0xFF168E82)
                              : const Color(0xFF91A09D),
                        ),
                        labelStyle: const TextStyle(fontSize: 11),
                        backgroundColor: Colors.white,
                        selectedColor: const Color(0xFFE2F5F1),
                        side: BorderSide(
                          color: _selectedTopics.contains(topic)
                              ? const Color(0xFF168E82)
                              : const Color(0xFFE8EFED),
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
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 9),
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
                    fontSize: 11,
                    color: _selectedDuration == duration
                        ? Colors.white
                        : const Color(0xFF667A75),
                  ),
                  backgroundColor: Colors.white,
                  selectedColor: const Color(0xFF168E82),
                  side: BorderSide(
                    color: _selectedDuration == duration
                        ? const Color(0xFF168E82)
                        : const Color(0xFFE8EFED),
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
              color: Color(0xFFB34343),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 20),
        _buildSafetyNote(),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _continue,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF168E82),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            child: const Text(
              'Lihat Ringkasan',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummary() {
    final topics = _selectedTopics.isEmpty
        ? 'Tidak ada keluhan yang dicatat'
        : _selectedTopics.join(', ');
    final duration = _selectedDuration ?? 'Tidak berlaku';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: const Color(0xFFE2F5F1),
            borderRadius: BorderRadius.circular(17),
          ),
          child: const Icon(
            Icons.fact_check_rounded,
            color: Color(0xFF168E82),
            size: 30,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Ringkasan pemeriksaan',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Berikut catatan dari jawaban Anda. Ini bukan diagnosis medis.',
          style: TextStyle(color: Color(0xFF718780), fontSize: 13),
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE8EFED)),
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
        const SizedBox(height: 14),
        _buildSafetyNote(),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: widget.onBookAppointment,
            icon: const Icon(Icons.calendar_month_rounded, size: 19),
            label: const Text('Buat janji dengan dokter'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF168E82),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton(
            onPressed: widget.onBack,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF168E82),
              side: const BorderSide(color: Color(0xFFDCEFEA)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            child: const Text('Kembali ke beranda'),
          ),
        ),
      ],
    );
  }

  Widget _buildSafetyNote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: Color(0xFFB27A20), size: 19),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Pemeriksaan ini hanya membantu merangkum informasi, bukan mendiagnosis atau menggantikan tenaga kesehatan. Jika ini keadaan darurat, segera hubungi layanan darurat setempat.',
              style: TextStyle(
                color: Color(0xFF795C2D),
                fontSize: 11,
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
    final accent = selected ? const Color(0xFF168E82) : const Color(0xFF718780);

    return Material(
      color: selected ? const Color(0xFFEAF7F4) : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? const Color(0xFF168E82)
                  : const Color(0xFFE8EFED),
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
                    color: const Color(0xFF263B36),
                    fontSize: 12,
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
          style: const TextStyle(color: Color(0xFF91A09D), fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF263B36),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _HealthBanner extends StatelessWidget {
  const _HealthBanner({required this.onStartCheck});

  final VoidCallback onStartCheck;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 400;
        return Container(
          height: compact ? 195 : 170,
          padding: const EdgeInsets.fromLTRB(22, 14, 14, 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF138F84), Color(0xFF20B6A5)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cek kesehatan Anda\nsecara rutin',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: onStartCheck,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF168E82),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      child: const Text(
                        'Mulai Pemeriksaan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 5,
                child: Center(
                  child: Container(
                    width: compact ? 88 : 124,
                    height: compact ? 88 : 124,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.health_and_safety_rounded,
                      color: const Color(0xFFE9FFFB),
                      size: compact ? 66 : 92,
                    ),
                  ),
                ),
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
    required this.color,
  });

  final IconData icon;
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 122,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEAF0EE)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              Text(
                title,
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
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
    color: Color(0xFF168E82),
    background: Color(0xFFE2F5F1),
  ),
  _HealthNotification(
    id: 2,
    title: 'Janji temu dikonfirmasi',
    message:
        'Janji konsultasi Anda telah dikonfirmasi. Siapkan pertanyaan untuk dokter.',
    time: 'Kemarin • 15:42',
    category: 'Janji temu',
    icon: Icons.event_available_rounded,
    color: Color(0xFF4D9BC4),
    background: Color(0xFFE2F3FA),
  ),
  _HealthNotification(
    id: 3,
    title: 'Tips kesehatan baru',
    message:
        'Baca panduan sederhana menjaga kualitas tidur dan rutinitas istirahat.',
    time: 'Kemarin • 09:15',
    category: 'Artikel',
    icon: Icons.menu_book_rounded,
    color: Color(0xFF727DB1),
    background: Color(0xFFE8EAF8),
  ),
  _HealthNotification(
    id: 4,
    title: 'Jangan lupa jaga hidrasi',
    message:
        'Luangkan waktu untuk minum air putih secara berkala sepanjang hari.',
    time: '1 Desember • 10:30',
    category: 'Kesehatan',
    icon: Icons.water_drop_rounded,
    color: Color(0xFF4D9BC4),
    background: Color(0xFFE2F3FA),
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
      padding: EdgeInsets.fromLTRB(isWide ? 34 : 20, 18, isWide ? 34 : 20, 32),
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
                    style: IconButton.styleFrom(backgroundColor: Colors.white),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Notifikasi',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _ProfileAvatar(onTap: widget.onProfileTap),
                ],
              ),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF138F84), Color(0xFF20B6A5)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.notifications_active_rounded,
                        color: Colors.white,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 13),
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
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Info janji temu dan kabar kesehatan Anda',
                            style: TextStyle(
                              color: Color(0xFFE8FFFB),
                              fontSize: 11,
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
                      ),
                    ),
                  ),
                  if (unreadCount > 0)
                    IconButton(
                      onPressed: widget.onReadAll,
                      tooltip: 'Tandai semua dibaca',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF168E82),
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
        color: selected ? Colors.white : const Color(0xFF667A75),
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
      backgroundColor: Colors.white,
      selectedColor: const Color(0xFF168E82),
      side: BorderSide(
        color: selected ? const Color(0xFF168E82) : const Color(0xFFE8EFED),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 38),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EFED)),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 38,
            color: Color(0xFF91A09D),
          ),
          SizedBox(height: 10),
          Text(
            'Tidak ada notifikasi baru',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 4),
          Text(
            'Pemberitahuan yang belum dibaca akan muncul di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF91A09D), fontSize: 12),
          ),
        ],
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
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isRead ? Colors.white : const Color(0xFFFCFEFD),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isRead ? const Color(0xFFEAF0EE) : const Color(0xFFDCEFEA),
            ),
          ),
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
                              fontSize: 13,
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
                              color: Color(0xFF168E82),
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
                        color: Color(0xFF718780),
                        fontSize: 11,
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
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          '•',
                          style: TextStyle(
                            color: Color(0xFFB3C0BD),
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
                              color: Color(0xFF91A09D),
                              fontSize: 10,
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
        ),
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
  });

  final VoidCallback onSignOut;
  final String initialName;
  final String initialEmail;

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
      padding: EdgeInsets.fromLTRB(isWide ? 34 : 20, 18, isWide ? 34 : 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (!isWide) const _Brand(compact: true),
                  if (!isWide) const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Profil saya',
                      style: TextStyle(
                        fontSize: isWide ? 23 : 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (!isWide)
                    _ProfileAvatar(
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
                      ? (constraints.maxWidth - 16) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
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
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE6F7F2), Color(0xFFF4FAF8)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDCEFEA)),
      ),
      child: Row(
        children: [
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: _editProfile,
              borderRadius: BorderRadius.circular(20),
              child: const SizedBox(
                width: 66,
                height: 66,
                child: Icon(
                  Icons.person_rounded,
                  size: 40,
                  color: Color(0xFF168E82),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF718780),
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8F0E9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Pasien Sehatku',
                    style: TextStyle(
                      color: Color(0xFF168E82),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: _editProfile,
            tooltip: 'Edit profil',
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF168E82),
            ),
            icon: const Icon(Icons.edit_rounded, size: 19),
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
          foregroundColor: const Color(0xFF168E82),
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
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
            value: 'Belum ditambahkan',
          ),
          const Divider(height: 22),
          const _ProfileInfoRow(
            icon: Icons.wc_rounded,
            label: 'Jenis kelamin',
            value: 'Belum ditambahkan',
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
                color: Color(0xFF168E82),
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
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Pengingat janji dan kabar kesehatan',
                      style: TextStyle(fontSize: 11, color: Color(0xFF91A09D)),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _notificationsEnabled,
                activeThumbColor: const Color(0xFF168E82),
                onChanged: (value) =>
                    setState(() => _notificationsEnabled = value),
              ),
            ],
          ),
          const Divider(height: 18),
          _ProfileActionRow(
            icon: Icons.lock_outline_rounded,
            title: 'Privasi dan keamanan',
            onTap: () => _showMessage('Pengaturan privasi siap dikembangkan'),
          ),
          const Divider(height: 18),
          _ProfileActionRow(
            icon: Icons.help_outline_rounded,
            title: 'Pusat bantuan',
            onTap: () => _showMessage('Pusat bantuan siap dikembangkan'),
          ),
          const Divider(height: 18),
          _ProfileActionRow(
            icon: Icons.logout_rounded,
            title: 'Keluar dari akun',
            color: const Color(0xFFD85C5C),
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
              backgroundColor: const Color(0xFFD85C5C),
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
      title: const Text('Ubah profil'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama lengkap'),
            ),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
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
            backgroundColor: const Color(0xFF168E82),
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
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAF0EE)),
      ),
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
        Icon(icon, size: 19, color: const Color(0xFF168E82)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Color(0xFF91A09D), fontSize: 10),
              ),
              const SizedBox(height: 3),
              Text(
                value.isEmpty ? 'Belum ditambahkan' : value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF263B36),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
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
    this.color = const Color(0xFF667A75),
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
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Icon(icon, size: 19, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 19,
              color: Color(0xFFA6B3B0),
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
  const ArticlesPage({super.key, required this.onProfileTap});

  final VoidCallback onProfileTap;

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
  ];

  static const _articles = [
    _HealthArticle(
      title: '7 Cara Menjaga Imun Tubuh',
      category: 'Gaya Hidup',
      readTime: '5 menit baca',
      summary: 'Kebiasaan sederhana untuk membantu menjaga daya tahan tubuh.',
      icon: Icons.local_florist_rounded,
      color: Color(0xFF76A64D),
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
      color: Color(0xFF727DB1),
      background: Color(0xFFE8EAF8),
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
      color: Color(0xFFE49A55),
      background: Color(0xFFFFF0DC),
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
      color: Color(0xFF4D9BC4),
      background: Color(0xFFE2F3FA),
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
      color: Color(0xFF9778BE),
      background: Color(0xFFF0E8F8),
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
      color: Color(0xFF168E82),
      background: Color(0xFFE2F5F1),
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
      padding: EdgeInsets.fromLTRB(isWide ? 34 : 20, 18, isWide ? 34 : 20, 32),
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
        if (!isWide && !detail) const _Brand(compact: true),
        if (detail)
          IconButton(
            onPressed: () => setState(() => _openedArticle = null),
            tooltip: 'Kembali ke artikel',
            style: IconButton.styleFrom(backgroundColor: Colors.white),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        if (!isWide && !detail) const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                detail ? 'Bacaan Kesehatan' : 'Artikel Kesehatan',
                style: TextStyle(
                  color: isWide || detail
                      ? const Color(0xFF263B36)
                      : const Color(0xFF7D918C),
                  fontSize: isWide || detail ? 22 : 12,
                  fontWeight: isWide || detail
                      ? FontWeight.w800
                      : FontWeight.w500,
                ),
              ),
              if (!detail && !isWide)
                const Text(
                  'Temukan informasi untuk hidup lebih sehat',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
            ],
          ),
        ),
        if (!isWide) _ProfileAvatar(onTap: widget.onProfileTap, radius: 21),
      ],
    );
  }

  Widget _buildArticleList(bool isWide) {
    final filteredArticles = _articles.where((article) {
      final matchesCategory =
          _selectedCategory == 'Semua' || article.category == _selectedCategory;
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
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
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
                  color: selected ? Colors.white : const Color(0xFF667A75),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: Colors.white,
                selectedColor: const Color(0xFF168E82),
                side: BorderSide(
                  color: selected
                      ? const Color(0xFF168E82)
                      : const Color(0xFFE8EFED),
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
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
            Text(
              '${filteredArticles.length} artikel',
              style: const TextStyle(color: Color(0xFF91A09D), fontSize: 12),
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
              final spacing = 14.0;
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
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8EFED)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: Color(0xFF96A7A3)),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: const InputDecoration(
                hintText: 'Cari artikel kesehatan',
                hintStyle: TextStyle(color: Color(0xFFA2B0AD), fontSize: 13),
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
      color: const Color(0xFF168E82),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () => setState(() => _openedArticle = article),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          constraints: const BoxConstraints(minHeight: 166),
          padding: EdgeInsets.all(isWide ? 24 : 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF138F84), Color(0xFF20B6A5)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(20),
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
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'PILIHAN EDITOR',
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
                        fontSize: isWide ? 22 : 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      article.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFE8FFFB),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Baca artikel',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 3),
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
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.health_and_safety_rounded,
                      color: Colors.white,
                      size: 58,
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EFED)),
      ),
      child: const Column(
        children: [
          Icon(Icons.article_outlined, size: 38, color: Color(0xFF91A09D)),
          SizedBox(height: 10),
          Text(
            'Artikel tidak ditemukan',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 4),
          Text(
            'Coba kata kunci atau topik yang berbeda.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF91A09D), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildArticleDetail(_HealthArticle article, bool isWide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(isWide, detail: true),
        const SizedBox(height: 22),
        Container(
          width: double.infinity,
          height: isWide ? 230 : 170,
          decoration: BoxDecoration(
            color: article.background,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            article.icon,
            color: article.color,
            size: isWide ? 100 : 76,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: article.background,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            article.category,
            style: TextStyle(
              color: article.color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          article.title,
          style: TextStyle(
            fontSize: isWide ? 30 : 24,
            height: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(
              Icons.schedule_rounded,
              size: 15,
              color: Color(0xFF91A09D),
            ),
            const SizedBox(width: 5),
            Text(
              article.readTime,
              style: const TextStyle(color: Color(0xFF91A09D), fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          article.summary,
          style: const TextStyle(
            color: Color(0xFF526660),
            fontSize: 15,
            height: 1.6,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        for (final paragraph in article.content) ...[
          Text(
            paragraph,
            style: const TextStyle(
              color: Color(0xFF526660),
              fontSize: 14,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 14),
        ],
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF5F2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Informasi ini bersifat edukatif dan tidak menggantikan diagnosis atau saran dari tenaga kesehatan.',
            style: TextStyle(
              color: Color(0xFF39766D),
              fontSize: 12,
              height: 1.5,
            ),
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
    required this.onTap,
  });

  final _HealthArticle article;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEAF0EE)),
          ),
          child: Row(
            children: [
              Container(
                width: compact ? 62 : 54,
                height: compact ? 62 : 54,
                decoration: BoxDecoration(
                  color: article.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(article.icon, color: article.color, size: 29),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: article.color,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      article.readTime,
                      style: const TextStyle(
                        color: Color(0xFF91A09D),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFFA6B3B0)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleList extends StatelessWidget {
  const _ArticleList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _article(
          Icons.local_florist_rounded,
          const Color(0xFFEAF5D7),
          const Color(0xFF76A64D),
          '7 Cara Menjaga Imun Tubuh',
          'Gaya hidup • 5 menit',
        ),
        const SizedBox(height: 10),
        _article(
          Icons.bedtime_rounded,
          const Color(0xFFE8EAF8),
          const Color(0xFF727DB1),
          'Pentingnya Tidur Berkualitas',
          'Pola hidup • 4 menit',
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
    return Container(
      height: 82,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEAF0EE)),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 32),
          ),
          const SizedBox(width: 12),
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
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF91A09D),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFFA6B3B0)),
        ],
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({required this.onProfileTap});

  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Statistik Kesehatan',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEAF0EE)),
          ),
          child: const Column(
            children: [
              _HealthMetric(
                icon: Icons.favorite_rounded,
                title: 'Detak Jantung',
                value: '72',
                unit: 'bpm',
                color: Color(0xFFF19B8E),
              ),
              Divider(height: 28),
              _HealthMetric(
                icon: Icons.water_drop_rounded,
                title: 'Tekanan Darah',
                value: '118/78',
                unit: 'mmHg',
                color: Color(0xFF6FAFEA),
              ),
              Divider(height: 28),
              _HealthMetric(
                icon: Icons.monitor_weight_rounded,
                title: 'Berat Badan',
                value: '54',
                unit: 'kg',
                color: Color(0xFF7FC7A9),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Janji Mendatang',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEAF0EE)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  _ProfileAvatar(onTap: onProfileTap, radius: 23),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'dr. Maya Putri',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Dokter Umum',
                          style: TextStyle(
                            color: Color(0xFF91A09D),
                            fontSize: 11,
                          ),
                        ),
                      ],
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
                  color: const Color(0xFFF4F8F7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 15,
                      color: Color(0xFF168E82),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Rabu, 2 Desember',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 6),
                    Text(
                      '09:30',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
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
    required this.color,
  });

  final IconData icon;
  final String title;
  final String value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Color(0xFF91A09D), fontSize: 11),
              ),
              const SizedBox(height: 3),
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    color: Color(0xFF263B36),
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                  children: [
                    TextSpan(text: value),
                    TextSpan(
                      text: ' $unit',
                      style: const TextStyle(
                        color: Color(0xFF91A09D),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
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
