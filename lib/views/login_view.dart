import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import 'warga_view.dart';
import 'jukir_view.dart';
import 'admin_view.dart';
import 'petugas_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  // Login Controllers
  final _loginIdController = TextEditingController();
  final _loginPasswordController = TextEditingController();

  // Register Controllers
  final _registerNameController = TextEditingController();
  final _registerIdController = TextEditingController(); // Email or NIK
  final _registerPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isRegisterMode = false;
  String _registerRole = 'Warga'; // 'Warga' or 'Jukir'
  bool _isDemoPanelExpanded = false;

  @override
  void dispose() {
    _loginIdController.dispose();
    _loginPasswordController.dispose();
    _registerNameController.dispose();
    _registerIdController.dispose();
    _registerPasswordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline_rounded, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _handleLogin(AppState appState) {
    final username = _loginIdController.text.trim();
    final password = _loginPasswordController.text;

    if (username.isEmpty || password.isEmpty) {
      _showError('Mohon isi semua field untuk masuk.');
      return;
    }

    // 1. Check Admin Account
    if (username == 'admin@palu.go.id' && password == 'admin123') {
      _loginPasswordController.clear();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AdminView()),
      );
      return;
    }

    // 2. Check Dishub Officer Account
    if (username == 'dishub@palu.go.id' && password == 'dishub123') {
      _loginPasswordController.clear();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const PetugasView(officerName: 'Heri (Dishub)')),
      );
      return;
    }

    // 3. Check Warga accounts (registered in AppState)
    final wargaMatch = appState.registeredWarga.firstWhere(
      (w) => w['email'] == username && w['password'] == password,
      orElse: () => {},
    );

    if (wargaMatch.isNotEmpty) {
      _loginPasswordController.clear();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const WargaView()),
      );
      return;
    }

    // 4. Check Jukir accounts (registered in AppState)
    final jukirMatch = appState.jukirs.firstWhere(
      (j) => j.nik == username && j.password == password,
      orElse: () => null as dynamic,
    );

    if (jukirMatch != null) {
      _loginPasswordController.clear();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => JukirView(jukir: jukirMatch)),
      );
      return;
    }

    _showError('Email, NIK, atau Kata Sandi salah!');
  }

  void _handleRegister(AppState appState) {
    final name = _registerNameController.text.trim();
    final idVal = _registerIdController.text.trim();
    final password = _registerPasswordController.text;

    if (name.isEmpty || idVal.isEmpty || password.isEmpty) {
      _showError('Mohon lengkapi seluruh kolom pendaftaran.');
      return;
    }

    if (password.length < 4) {
      _showError('Kata sandi harus minimal 4 karakter.');
      return;
    }

    if (_registerRole == 'Warga') {
      if (!idVal.contains('@') || !idVal.contains('.')) {
        _showError('Format email warga tidak valid.');
        return;
      }

      // Check if already registered
      final exists = appState.registeredWarga.any((w) => w['email'] == idVal);
      if (exists) {
        _showError('Email warga sudah terdaftar.');
        return;
      }

      appState.registerWarga(name: name, email: idVal, password: password);
      _showSuccess('Pendaftaran Warga Berhasil! Silakan Masuk.');
      
      // Auto-fill login field and switch back
      setState(() {
        _loginIdController.text = idVal;
        _loginPasswordController.text = password;
        _isRegisterMode = false;
        // Clear register controllers
        _registerNameController.clear();
        _registerIdController.clear();
        _registerPasswordController.clear();
      });
    } else {
      // Jukir registration
      if (idVal.length < 10) {
        _showError('NIK Dishub harus valid (minimal 10 digit).');
        return;
      }

      // Check if already registered
      final exists = appState.jukirs.any((j) => j.nik == idVal);
      if (exists) {
        _showError('NIK Juru Parkir sudah terdaftar.');
        return;
      }

      appState.registerJukir(name: name, nik: idVal, password: password);
      _showSuccess('Pendaftaran Jukir Berhasil! Akun Anda menunggu verifikasi Bapenda.');

      // Auto-fill login field and switch back
      setState(() {
        _loginIdController.text = idVal;
        _loginPasswordController.text = password;
        _isRegisterMode = false;
        // Clear register controllers
        _registerNameController.clear();
        _registerIdController.clear();
        _registerPasswordController.clear();
      });
    }
  }

  void _quickFill(String id, String pwd) {
    setState(() {
      _isRegisterMode = false;
      _loginIdController.text = id;
      _loginPasswordController.text = pwd;
    });
    _showSuccess('Data simulasi akun berhasil diisi!');
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Background soft circles decoration
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: theme.primaryColor.withOpacity(0.04),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: theme.primaryColor.withOpacity(0.03),
                shape: BoxShape.circle,
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Header Logo / Icon
                            Center(
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: theme.primaryColor.withOpacity(0.08),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: theme.primaryColor.withOpacity(0.1), width: 1.5),
                                ),
                                child: Icon(
                                  Icons.local_parking_rounded,
                                  color: theme.primaryColor,
                                  size: 44,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            
                            // Title
                            Text(
                              'PALU SMART PARKING',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Pusat Digitalisasi Retribusi Perparkiran Daerah\nKota Palu',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 28),

                            // Card Form container
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: Colors.grey.shade100),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  )
                                ],
                              ),
                              child: _isRegisterMode 
                                ? _buildRegisterForm(appState, theme) 
                                : _buildLoginForm(appState, theme),
                            ),
                            const SizedBox(height: 20),

                            // Toggle Sign In / Register
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _isRegisterMode ? 'Sudah memiliki akun? ' : 'Belum memiliki akun? ',
                                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _isRegisterMode = !_isRegisterMode;
                                    });
                                  },
                                  child: Text(
                                    _isRegisterMode ? 'Masuk' : 'Daftar Sekarang',
                                    style: TextStyle(
                                      color: theme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Collapsible Simulation Quick Access Panel
                _buildSimulationPanel(appState, theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm(AppState appState, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'MASUK KE AKUN',
          style: TextStyle(
            color: theme.primaryColor,
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 16),

        // Email / NIK Field
        TextFormField(
          controller: _loginIdController,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
          decoration: InputDecoration(
            hintText: 'Surel / NIK Jukir',
            prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
            filled: true,
            fillColor: const Color(0xFFF1F3F9),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
        const SizedBox(height: 12),

        // Password Field
        TextFormField(
          controller: _loginPasswordController,
          obscureText: _obscurePassword,
          style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
          decoration: InputDecoration(
            hintText: 'Kata Sandi',
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 20,
                color: Colors.grey,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            filled: true,
            fillColor: const Color(0xFFF1F3F9),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
        const SizedBox(height: 20),

        // Sign In Button
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () => _handleLogin(appState),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('MASUK', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
              SizedBox(width: 8),
              Icon(Icons.login_rounded, size: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterForm(AppState appState, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'DAFTAR AKUN BARU',
          style: TextStyle(
            color: theme.primaryColor,
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),

        // Segmented Role Select
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Warga')),
                selected: _registerRole == 'Warga',
                selectedColor: theme.primaryColor.withOpacity(0.15),
                backgroundColor: const Color(0xFFF1F3F9),
                labelStyle: TextStyle(
                  color: _registerRole == 'Warga' ? theme.primaryColor : Colors.grey.shade700,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                onSelected: (val) {
                  if (val) setState(() => _registerRole = 'Warga');
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Juru Parkir')),
                selected: _registerRole == 'Jukir',
                selectedColor: theme.primaryColor.withOpacity(0.15),
                backgroundColor: const Color(0xFFF1F3F9),
                labelStyle: TextStyle(
                  color: _registerRole == 'Jukir' ? theme.primaryColor : Colors.grey.shade700,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                onSelected: (val) {
                  if (val) setState(() => _registerRole = 'Jukir');
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Full Name Field
        TextFormField(
          controller: _registerNameController,
          style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
          decoration: InputDecoration(
            hintText: 'Nama Lengkap',
            prefixIcon: const Icon(Icons.badge_outlined, size: 20),
            filled: true,
            fillColor: const Color(0xFFF1F3F9),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
        const SizedBox(height: 12),

        // Unique ID (Email or NIK)
        TextFormField(
          controller: _registerIdController,
          keyboardType: _registerRole == 'Warga' ? TextInputType.emailAddress : TextInputType.number,
          style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
          decoration: InputDecoration(
            hintText: _registerRole == 'Warga' ? 'Alamat Email Warga' : 'NIK Dishub Jukir',
            prefixIcon: Icon(_registerRole == 'Warga' ? Icons.email_outlined : Icons.credit_card_rounded, size: 20),
            filled: true,
            fillColor: const Color(0xFFF1F3F9),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
        const SizedBox(height: 12),

        // Password Field
        TextFormField(
          controller: _registerPasswordController,
          obscureText: _obscurePassword,
          style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
          decoration: InputDecoration(
            hintText: 'Kata Sandi Baru',
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 20,
                color: Colors.grey,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            filled: true,
            fillColor: const Color(0xFFF1F3F9),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
        const SizedBox(height: 20),

        // Register Button
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () => _handleRegister(appState),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('DAFTAR AKUN', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              SizedBox(width: 8),
              Icon(Icons.person_add_alt_rounded, size: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSimulationPanel(AppState appState, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Expand/Collapse Header Button
          InkWell(
            onTap: () {
              setState(() {
                _isDemoPanelExpanded = !_isDemoPanelExpanded;
              });
            },
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.settings_suggest_rounded, color: theme.primaryColor, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'SIMULASI QUICK LOGIN (AKUN DEMO)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    _isDemoPanelExpanded ? Icons.keyboard_arrow_down_rounded : Icons.keyboard_arrow_up_rounded,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),

          // Collapsible List of Quick login options
          if (_isDemoPanelExpanded)
            Container(
              padding: const EdgeInsets.only(left: 20, right: 20, bottom: 24, top: 4),
              height: 120,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  // Option 1: Warga
                  _buildQuickLoginChip(
                    role: 'Warga',
                    name: 'Warga Palu',
                    email: 'warga@palusmartcity.go.id',
                    pwd: 'password',
                    color: Colors.teal,
                    theme: theme,
                  ),
                  const SizedBox(width: 12),
                  // Option 2: Jukir Rahmad
                  _buildQuickLoginChip(
                    role: 'Jukir',
                    name: 'Jukir Rahmad',
                    email: '7271012345670001',
                    pwd: 'password',
                    color: Colors.orange,
                    theme: theme,
                  ),
                  const SizedBox(width: 12),
                  // Option 3: Admin Bapenda
                  _buildQuickLoginChip(
                    role: 'Admin',
                    name: 'Admin Bapenda',
                    email: 'admin@palu.go.id',
                    pwd: 'admin123',
                    color: Colors.blue,
                    theme: theme,
                  ),
                  const SizedBox(width: 12),
                  // Option 4: Petugas Dishub
                  _buildQuickLoginChip(
                    role: 'Petugas',
                    name: 'Petugas Dishub',
                    email: 'dishub@palu.go.id',
                    pwd: 'dishub123',
                    color: Colors.red,
                    theme: theme,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuickLoginChip({
    required String role,
    required String name,
    required String email,
    required String pwd,
    required Color color,
    required ThemeData theme,
  }) {
    return InkWell(
      onTap: () => _quickFill(email, pwd),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 140,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                role,
                style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1E293B)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              email,
              style: TextStyle(fontSize: 9, color: Colors.grey.shade600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
