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
  String _selectedRole = 'Warga';
  String? _selectedJukirId;
  String? _selectedPetugasName;

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Theme.of(context);

    // Default selection if empty
    _selectedJukirId ??= appState.jukirs.first.id;
    _selectedPetugasName ??= 'Heri (Dishub)';

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Sleek Dark Slate
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Logo / Icon
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.blueAccent.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.blueAccent.withOpacity(0.3), width: 2),
                    ),
                    child: const Icon(
                      Icons.local_parking_rounded,
                      color: Colors.blueAccent,
                      size: 48,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Title
                const Text(
                  'PALU SMART PARKING',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sistem Digitalisasi Perparkiran & Pemulihan PAD\nBadan Pendapatan Daerah & Dinas Perhubungan Kota Palu',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 36),

                // Card Selector Title
                const Text(
                  'PILIH ROLE PENGGUNA',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // Grid of roles
                Row(
                  children: [
                    Expanded(
                      child: _buildRoleCard(
                        role: 'Warga',
                        icon: Icons.people_alt_rounded,
                        title: 'Warga Kota',
                        color: Colors.tealAccent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildRoleCard(
                        role: 'Jukir',
                        icon: Icons.badge_rounded,
                        title: 'Juru Parkir',
                        color: Colors.orangeAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildRoleCard(
                        role: 'Admin',
                        icon: Icons.admin_panel_settings_rounded,
                        title: 'Bapenda / Admin',
                        color: Colors.blueAccent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildRoleCard(
                        role: 'Petugas',
                        icon: Icons.local_police_rounded,
                        title: 'Petugas Dishub',
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Dynamic options based on selection
                if (_selectedRole == 'Jukir') ...[
                  _buildDropdownContainer(
                    label: 'PILIH AKUN JUKIR (SIMULASI)',
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        dropdownColor: const Color(0xFF1E293B),
                        value: _selectedJukirId,
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                        isExpanded: true,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        onChanged: (val) => setState(() => _selectedJukirId = val),
                        items: appState.jukirs.map((j) {
                          final spot = appState.spots.firstWhere(
                            (s) => s.id == j.assignedSpotId,
                            orElse: () => appState.spots.first,
                          );
                          return DropdownMenuItem(
                            value: j.id,
                            child: Text('${j.name} - Assigned: ${spot.streetName}'),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ] else if (_selectedRole == 'Petugas') ...[
                  _buildDropdownContainer(
                    label: 'PILIH AKUN PETUGAS (SIMULASI)',
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        dropdownColor: const Color(0xFF1E293B),
                        value: _selectedPetugasName,
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                        isExpanded: true,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        onChanged: (val) => setState(() => _selectedPetugasName = val),
                        items: const [
                          DropdownMenuItem(value: 'Heri (Dishub)', child: Text('Heri - Regu I Dishub Palu')),
                          DropdownMenuItem(value: 'Reza (Dishub)', child: Text('Reza - Regu II Dishub Palu')),
                          DropdownMenuItem(value: 'Agus (Satpol PP)', child: Text('Agus - Regu I Satpol PP Palu')),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Action Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _getRoleColor(_selectedRole),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 8,
                    shadowColor: _getRoleColor(_selectedRole).withOpacity(0.4),
                  ),
                  onPressed: () {
                    _navigateToDashboard(context, appState);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'MASUK SISTEM',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
                ),
                
                const SizedBox(height: 48),
                // Footer
                const Center(
                  child: Text(
                    'Palu Smart City Initiative © 2026',
                    style: TextStyle(color: Colors.white30, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard({
    required String role,
    required IconData icon,
    required String title,
    required Color color,
  }) {
    final isSelected = _selectedRole == role;
    return GestureDetector(
      onTap: () => setState(() => _selectedRole = role),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E293B) : const Color(0xFF131C2E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.white.withOpacity(0.05),
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.15),
                    blurRadius: 10,
                    spreadRadius: 2,
                  )
                ]
              : [],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? color : Colors.white54,
              size: 32,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownContainer({required String label, child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF131C2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'Warga':
        return Colors.tealAccent.shade400;
      case 'Jukir':
        return Colors.orangeAccent.shade200;
      case 'Admin':
        return Colors.blueAccent.shade200;
      case 'Petugas':
        return Colors.redAccent.shade200;
      default:
        return Colors.blueAccent;
    }
  }

  void _navigateToDashboard(BuildContext context, AppState appState) {
    Widget targetView;
    switch (_selectedRole) {
      case 'Warga':
        targetView = const WargaView();
        break;
      case 'Jukir':
        final selectedJukir = appState.jukirs.firstWhere((j) => j.id == _selectedJukirId);
        targetView = JukirView(jukir: selectedJukir);
        break;
      case 'Admin':
        targetView = const AdminView();
        break;
      case 'Petugas':
        targetView = PetugasView(officerName: _selectedPetugasName!);
        break;
      default:
        targetView = const WargaView();
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => targetView),
    );
  }
}
