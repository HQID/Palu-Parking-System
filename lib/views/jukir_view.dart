import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/jukir.dart';
import '../models/parking_spot.dart';
import 'iot_view.dart';
import '../widgets/placeholder_image.dart';

class JukirView extends StatefulWidget {
  final ParkingAttendant jukir;

  const JukirView({super.key, required this.jukir});

  @override
  State<JukirView> createState() => _JukirViewState();
}

class _JukirViewState extends State<JukirView> {
  int _currentIndex = 0;

  // Form State
  String _selectedVehicle = 'Mobil';
  final _plateController = TextEditingController();
  
  // Dialog State
  bool _isGeneratingQR = false;
  String? _generatedQRData;
  double _paymentAmount = 0.0;

  @override
  void dispose() {
    _plateController.dispose();
    super.dispose();
  }

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Theme.of(context);
    
    // Dynamically retrieve the latest state of this jukir from the appState database
    final currentJukir = appState.jukirs.firstWhere(
      (j) => j.id == widget.jukir.id,
      orElse: () => widget.jukir,
    );

    // Find assigned spot if verified
    ParkingSpot? assignedSpot;
    if (currentJukir.isVerified && currentJukir.assignedSpotId.isNotEmpty) {
      assignedSpot = appState.spots.firstWhere(
        (s) => s.id == currentJukir.assignedSpotId,
        orElse: () => appState.spots.first,
      );
    }

    final List<Widget> pages = [
      _buildBerandaJukir(context, appState, currentJukir, assignedSpot),
      _buildScannerQRIS(context, appState, currentJukir, assignedSpot),
      _buildRiwayatJukir(context, appState, currentJukir),
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        title: Text(
          _currentIndex == 0 
              ? 'Digital ID Jukir' 
              : _currentIndex == 1 
                  ? 'E-Parking QRIS' 
                  : 'Riwayat Harian'
        ),
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            onPressed: () {
              Navigator.pop(context); // Go back to login
            },
          )
        ],
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFFF39C12), // Official Jukir Amber Orange
              ),
              currentAccountPicture: PlaceholderAvatar(
                name: currentJukir.name,
                radius: 36,
              ),
              accountName: Text(
                currentJukir.name,
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              accountEmail: Text('NIK: ${currentJukir.nik}', style: const TextStyle(color: Colors.white70)),
            ),
            ListTile(
              leading: const Icon(Icons.badge_rounded, color: Color(0xFFF39C12)),
              title: const Text('Digital ID Card', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 0);
              },
            ),
            ListTile(
              leading: const Icon(Icons.qr_code_scanner_rounded, color: Color(0xFFF39C12)),
              title: const Text('Simulasi QRIS Pembayaran', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 1);
              },
            ),
            ListTile(
              leading: const Icon(Icons.history_rounded, color: Color(0xFFF39C12)),
              title: const Text('Riwayat Transaksi Harian', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 2);
              },
            ),
            Divider(color: Colors.grey.shade200),
            ListTile(
              leading: const Icon(Icons.sensors_rounded, color: Colors.teal),
              title: const Text(
                'Monitoring IoT',
                style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
              ),
              subtitle: Text('Status: Tahap Pengembangan', style: TextStyle(color: Colors.grey.shade500, fontSize: 10)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const IoTView()),
                );
              },
            ),
          ],
        ),
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            )
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFFF39C12),
          unselectedItemColor: Colors.grey.shade400,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.badge_rounded),
              label: 'Digital ID',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.qr_code_scanner_rounded),
              label: 'E-Parking',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded),
              label: 'Transaksi',
            ),
          ],
        ),
      ),
    );
  }

  // Page 1: Digital ID Card
  Widget _buildBerandaJukir(BuildContext context, AppState appState, ParkingAttendant jukir, ParkingSpot? spot) {
    final double todayEarnings = jukir.isVerified ? appState.getJukirTodayEarnings(jukir.id) : 0.0;
    final int todayTxCount = jukir.isVerified ? appState.getJukirTodayTransactions(jukir.id).length : 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Verification Warning Banner for Unverified Jukirs
          if (!jukir.isVerified) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.pending_actions_rounded, color: Colors.orange.shade800, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AKUN BELUM DIVERIFIKASI',
                          style: TextStyle(color: Colors.orange.shade900, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pendaftaran Anda sedang ditinjau oleh Admin Bapenda Palu. Area bertugas dan QRIS E-Parking akan otomatis aktif setelah Anda diverifikasi.',
                          style: TextStyle(color: Colors.orange.shade900, fontSize: 11, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Sleek Digital Badge
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: jukir.isVerified ? const Color(0xFFF39C12).withOpacity(0.3) : Colors.grey.shade200,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: jukir.isVerified 
                      ? const Color(0xFFF39C12).withOpacity(0.08) 
                      : Colors.black.withOpacity(0.02),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: Column(
              children: [
                // Dishub / Pemkot Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_city_rounded, color: Color(0xFF64748B), size: 18),
                        const SizedBox(width: 6),
                        const Text(
                          'PEMKOT PALU',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: jukir.isVerified 
                            ? Colors.green.withOpacity(0.1) 
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: jukir.isVerified 
                              ? Colors.green.withOpacity(0.4) 
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: Text(
                        jukir.isVerified ? 'JUKIR RESMI' : 'PENDING VERIFIKASI',
                        style: TextStyle(
                          color: jukir.isVerified ? Colors.green.shade700 : Colors.grey.shade600, 
                          fontSize: 9, 
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(color: Color(0xFFE2E8F0), height: 24),
                const SizedBox(height: 8),

                // Jukir Avatar
                PlaceholderAvatar(
                  name: jukir.name,
                  radius: 50,
                ),
                const SizedBox(height: 16),

                // Jukir Details
                Text(
                  jukir.name.toUpperCase(),
                  style: const TextStyle(color: Color(0xFF1E293B), fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
                const SizedBox(height: 4),
                Text(
                  'NIK: ${jukir.nik}',
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, fontFamily: 'monospace'),
                ),
                const SizedBox(height: 20),

                // Assigned Parking spot info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FD),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.pin_drop_rounded, color: Color(0xFFF39C12), size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('WILAYAH TUGAS:', style: TextStyle(color: Color(0xFF64748B), fontSize: 8, fontWeight: FontWeight.bold)),
                            Text(
                              jukir.isVerified && spot != null 
                                  ? spot.streetName 
                                  : 'Belum Ditugaskan (Menunggu Verifikasi)',
                              style: TextStyle(
                                color: jukir.isVerified ? const Color(0xFF1E293B) : Colors.grey.shade500, 
                                fontSize: 12, 
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Barcode / Verification QR Code
                if (jukir.isVerified) ...[
                  Icon(Icons.qr_code_2_rounded, size: 80, color: const Color(0xFF1E293B).withOpacity(0.8)),
                  const SizedBox(height: 6),
                  Text(
                    'ID: PALU-SMARTPARK-${jukir.id.toUpperCase()}',
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontFamily: 'monospace'),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.lock_rounded, size: 40, color: Colors.grey.shade400),
                        const SizedBox(height: 8),
                        Text(
                          'QR Code ID Belum Aktif',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Daily stats card
          Row(
            children: [
              Expanded(
                child: _buildDashboardStat(
                  title: 'Pendapatan Hari Ini',
                  value: jukir.isVerified ? 'Rp ${_formatCurrency(todayEarnings)}' : '-',
                  color: Colors.green.shade700,
                  icon: Icons.monetization_on_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDashboardStat(
                  title: 'Total Transaksi',
                  value: jukir.isVerified ? '$todayTxCount unit' : '-',
                  color: const Color(0xFFF39C12),
                  icon: Icons.directions_car_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardStat({required String title, required String value, required Color color, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Icon(icon, color: color.withOpacity(0.7), size: 18),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // Page 2: E-Parking QRIS
  Widget _buildScannerQRIS(BuildContext context, AppState appState, ParkingAttendant jukir, ParkingSpot? spot) {
    if (!jukir.isVerified || spot == null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.qr_code_scanner_rounded, size: 64, color: Colors.grey.shade400),
              ),
              const SizedBox(height: 20),
              const Text(
                'Akses E-Parking Belum Aktif',
                style: TextStyle(color: Color(0xFF1E293B), fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Simulasi pembayaran QRIS dinamis tidak dapat diakses karena akun Juru Parkir Anda belum diverifikasi oleh Dinas Perhubungan & Bapenda.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.4),
              ),
            ],
          ),
        ),
      );
    }

    // Determine payment amount based on vehicle type
    double tariff = _selectedVehicle == 'Mobil' ? spot.tariffMobil : spot.tariffMotor;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF39C12).withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF39C12).withOpacity(0.2)),
            ),
            child: const Row(
              children: [
                Icon(Icons.qr_code_rounded, color: Color(0xFFF39C12), size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Metode Pembayaran QRIS Dinamis',
                        style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Masukkan jenis kendaraan warga dan plat nomor untuk membuat kode QRIS parkir digital langsung masuk PAD.',
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 11, height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Vehicle selection
          const Text('JENIS KENDARAAN', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildVehicleSelectCard(
                  type: 'Mobil',
                  icon: Icons.directions_car_rounded,
                  tariff: spot.tariffMobil,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildVehicleSelectCard(
                  type: 'Motor',
                  icon: Icons.motorcycle_rounded,
                  tariff: spot.tariffMotor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Plate input
          const Text('PLAT NOMOR KENDARAAN (OPSIONAL)', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _plateController,
            style: const TextStyle(color: Color(0xFF1E293B), fontSize: 15, fontFamily: 'monospace', fontWeight: FontWeight.bold),
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF1F3F9),
              hintText: 'CONTOH: DN 1234 AE',
              hintStyle: const TextStyle(color: Colors.black26, fontSize: 14),
              prefixIcon: const Icon(Icons.badge_outlined, color: Colors.grey),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 28),

          // Generate Button
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF39C12),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              setState(() {
                _paymentAmount = tariff;
                _generatedQRData = 'QRIS-PALU-${jukir.id}-${DateTime.now().millisecondsSinceEpoch}';
                _isGeneratingQR = true;
              });
              _showQRISDialog(context, appState, spot, jukir);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.qr_code_2_rounded, size: 20),
                const SizedBox(width: 8),
                Text(
                  'BUAT QRIS PEMBAYARAN (Rp ${_formatCurrency(tariff)})',
                  style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleSelectCard({required String type, required IconData icon, required double tariff}) {
    final isSelected = _selectedVehicle == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedVehicle = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF39C12).withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFFF39C12) : Colors.grey.shade200,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? const Color(0xFFF39C12) : Colors.grey.shade400, size: 36),
            const SizedBox(height: 10),
            Text(
              type,
              style: TextStyle(color: isSelected ? const Color(0xFF1E293B) : Colors.grey.shade600, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Rp ${_formatCurrency(tariff)}',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  void _showQRISDialog(BuildContext context, AppState appState, ParkingSpot spot, ParkingAttendant jukir) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // QRIS Brand Header
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'QRIS',
                        style: TextStyle(
                          color: Color(0xFF1E3A8A),
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'BAPENDA KOTA PALU',
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                    ),
                    const SizedBox(height: 16),
                    
                    // QR Code Image representation
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            Icons.qr_code_2_rounded,
                            size: 200,
                            color: Colors.black.withOpacity(0.9),
                          ),
                          // Small logo inside QRIS
                          Container(
                            color: Colors.white,
                            padding: const EdgeInsets.all(4),
                            child: const Icon(Icons.directions_car, color: Colors.blueAccent, size: 24),
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Amount & Spot
                    Text(
                      'Rp ${_formatCurrency(_paymentAmount)}',
                      style: TextStyle(color: Colors.green.shade700, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tarif: $_selectedVehicle ${_plateController.text.isNotEmpty ? "• ${_plateController.text.toUpperCase()}" : ""}',
                      style: const TextStyle(color: Color(0xFF1E293B), fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      spot.streetName,
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                    ),
                    const Divider(color: Color(0xFFE2E8F0), height: 24),

                    // Simulation Action Buttons
                    const Text(
                      'TINDAKAN SIMULASI USER',
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.grey.shade600,
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text('Batal'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              // Process mock payment
                              appState.processPayment(
                                spotId: spot.id,
                                jukirId: jukir.id,
                                vehicleType: _selectedVehicle,
                                plateNumber: _plateController.text.isNotEmpty ? _plateController.text : 'DN DUMMY',
                                amount: _paymentAmount,
                              );
                              
                              Navigator.pop(context); // Close dialog

                              // Show Success Alert
                              _showPaymentSuccessAlert(context);
                              
                              // Clear Form
                              _plateController.clear();
                            },
                            child: const Text('Bayar Sukses'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }
        );
      },
    );
  }

  void _showPaymentSuccessAlert(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.green, size: 60),
              const SizedBox(height: 16),
              const Text(
                'PEMBAYARAN BERHASIL!',
                style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                'Transaksi E-Parking QRIS Rp ${_formatCurrency(_paymentAmount)} berhasil tercatat di Bapenda Kota Palu.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF39C12),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('SELESAI'),
              ),
            ],
          ),
        );
      },
    );
  }

  // Page 3: Riwayat Transaksi Jukir
  Widget _buildRiwayatJukir(BuildContext context, AppState appState, ParkingAttendant jukir) {
    if (!jukir.isVerified) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.history_toggle_off_rounded, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              const Text(
                'Riwayat Transaksi Terkunci',
                style: TextStyle(color: Color(0xFF1E293B), fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Transaksi akan tercatat setelah akun Juru Parkir resmi diverifikasi.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    final txList = appState.getJukirTodayTransactions(jukir.id);

    if (txList.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada transaksi hari ini.',
          style: TextStyle(color: Color(0xFF64748B)),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: txList.length,
      itemBuilder: (context, index) {
        final tx = txList[index];
        return Card(
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.02),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade100)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: tx.vehicleType == 'Mobil' ? Colors.blue.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
              child: Icon(
                tx.vehicleType == 'Mobil' ? Icons.directions_car_rounded : Icons.motorcycle_rounded,
                color: tx.vehicleType == 'Mobil' ? Colors.blue : const Color(0xFFF39C12),
              ),
            ),
            title: Text(
              tx.plateNumber.toUpperCase(),
              style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontFamily: 'monospace'),
            ),
            subtitle: Text(
              '${tx.vehicleType} • ${_formatTime(tx.timestamp)}',
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
            ),
            trailing: Text(
              'Rp ${_formatCurrency(tx.amount)}',
              style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
        );
      },
    );
  }
}
