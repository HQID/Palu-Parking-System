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

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    
    // Find assigned spot
    final ParkingSpot assignedSpot = appState.spots.firstWhere(
      (s) => s.id == widget.jukir.assignedSpotId,
      orElse: () => appState.spots.first,
    );

    final List<Widget> pages = [
      _buildBerandaJukir(context, appState, assignedSpot),
      _buildScannerQRIS(context, appState, assignedSpot),
      _buildRiwayatJukir(context, appState),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        title: Text(_currentIndex == 0 ? 'Digital ID Jukir' : _currentIndex == 1 ? 'E-Parking QRIS' : 'Riwayat Harian'),
        elevation: 0,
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
        backgroundColor: const Color(0xFF0F172A),
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFF1E293B),
              ),
              currentAccountPicture: PlaceholderAvatar(
                name: widget.jukir.name,
                radius: 36,
              ),
              accountName: Text(
                widget.jukir.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: Text('NIK: ${widget.jukir.nik}'),
            ),
            ListTile(
              leading: const Icon(Icons.badge_rounded, color: Colors.white70),
              title: const Text('Digital ID Card', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 0);
              },
            ),
            ListTile(
              leading: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white70),
              title: const Text('Simulasi QRIS Pembayaran', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 1);
              },
            ),
            ListTile(
              leading: const Icon(Icons.history_rounded, color: Colors.white70),
              title: const Text('Riwayat Transaksi Harian', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 2);
              },
            ),
            const Divider(color: Colors.white10),
            ListTile(
              leading: const Icon(Icons.sensors_rounded, color: Colors.tealAccent),
              title: const Text(
                'Monitoring IoT',
                style: TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Status: Tahap Pengembangan', style: TextStyle(color: Colors.white30, fontSize: 10)),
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
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        backgroundColor: const Color(0xFF1E293B),
        selectedItemColor: Colors.orangeAccent.shade200,
        unselectedItemColor: Colors.white60,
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
    );
  }

  // Page 1: Digital ID Card
  Widget _buildBerandaJukir(BuildContext context, AppState appState, ParkingSpot spot) {
    final double todayEarnings = appState.getJukirTodayEarnings(widget.jukir.id);
    final int todayTxCount = appState.getJukirTodayTransactions(widget.jukir.id).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Sleek Digital Badge
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [const Color(0xFF1E293B), const Color(0xFF0F172A)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.orangeAccent.withOpacity(0.3), width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.orangeAccent.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 2,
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
                        const Icon(Icons.location_city, color: Colors.white70, size: 20),
                        const SizedBox(width: 6),
                        Text(
                          'PEMKOT PALU',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.withOpacity(0.5)),
                      ),
                      child: const Text(
                        'JUKIR RESMI',
                        style: TextStyle(color: Colors.greenAccent, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.white12, height: 24),
                const SizedBox(height: 8),

                // Jukir Avatar
                 PlaceholderAvatar(
                   name: widget.jukir.name,
                   radius: 50,
                 ),
                const SizedBox(height: 16),

                // Jukir Details
                Text(
                  widget.jukir.name.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
                const SizedBox(height: 4),
                Text(
                  'NIK: ${widget.jukir.nik}',
                  style: const TextStyle(color: Colors.white60, fontSize: 13, fontFamily: 'monospace'),
                ),
                const SizedBox(height: 20),

                // Assigned Parking spot info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.pin_drop_rounded, color: Colors.orangeAccent, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('WILAYAH TUGAS:', style: TextStyle(color: Colors.white54, fontSize: 8, fontWeight: FontWeight.bold)),
                            Text(
                              spot.name,
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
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
                Icon(Icons.qr_code_2_rounded, size: 80, color: Colors.white.withOpacity(0.8)),
                const SizedBox(height: 6),
                const Text(
                  'ID: PALU-SMARTPARK-089',
                  style: TextStyle(color: Colors.white30, fontSize: 10),
                ),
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
                  value: 'Rp ${_formatCurrency(todayEarnings)}',
                  color: Colors.greenAccent,
                  icon: Icons.monetization_on_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDashboardStat(
                  title: 'Total Transaksi',
                  value: '$todayTxCount unit',
                  color: Colors.orangeAccent,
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
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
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
                  style: const TextStyle(color: Colors.white60, fontSize: 11),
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
  Widget _buildScannerQRIS(BuildContext context, AppState appState, ParkingSpot spot) {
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
              color: Colors.orangeAccent.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orangeAccent.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.qr_code_rounded, color: Colors.orangeAccent, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Metode Pembayaran QRIS Dinamis',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Masukkan jenis kendaraan warga dan plat nomor untuk membuat kode QRIS parkir digital langsung masuk PAD.',
                        style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Vehicle selection
          const Text('JENIS KENDARAAN', style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.bold)),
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
          const Text('PLAT NOMOR KENDARAAN (OPSIONAL)', style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _plateController,
            style: const TextStyle(color: Colors.white, fontSize: 15, fontFamily: 'monospace', fontWeight: FontWeight.bold),
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF1E293B),
              hintText: 'CONTOH: DN 1234 AE',
              hintStyle: const TextStyle(color: Colors.white30, fontSize: 14),
              prefixIcon: const Icon(Icons.badge_outlined, color: Colors.white54),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 28),

          // Generate Button
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orangeAccent.shade200,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              setState(() {
                _paymentAmount = tariff;
                _generatedQRData = 'QRIS-PALU-${widget.jukir.id}-${DateTime.now().millisecondsSinceEpoch}';
                _isGeneratingQR = true;
              });
              _showQRISDialog(context, appState, spot);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.qr_code_2_rounded, size: 20),
                const SizedBox(width: 8),
                Text(
                  'BUAT QRIS PEMBAYARAN (Rp ${_formatCurrency(tariff)})',
                  style: const TextStyle(fontWeight: FontWeight.bold),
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
          color: isSelected ? Colors.orangeAccent.withOpacity(0.1) : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.orangeAccent : Colors.white.withOpacity(0.05),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? Colors.orangeAccent : Colors.white70, size: 36),
            const SizedBox(height: 10),
            Text(
              type,
              style: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Rp ${_formatCurrency(tariff)}',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  void _showQRISDialog(BuildContext context, AppState appState, ParkingSpot spot) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: const Color(0xFF1E293B),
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
                        color: Colors.white,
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
                      style: TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                    ),
                    const SizedBox(height: 16),
                    
                    // QR Code Image representation
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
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
                      style: const TextStyle(color: Colors.greenAccent, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tarif: $_selectedVehicle ${_plateController.text.isNotEmpty ? "• ${_plateController.text.toUpperCase()}" : ""}',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    Text(
                      spot.streetName,
                      style: const TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                    const Divider(color: Colors.white12, height: 24),

                    // Simulation Action Buttons
                    const Text(
                      'TINDAKAN SIMULASI USER',
                      style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white60,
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
                                jukirId: widget.jukir.id,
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
          backgroundColor: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 60),
              const SizedBox(height: 16),
              const Text(
                'PEMBAYARAN BERHASIL!',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                'Transaksi E-Parking QRIS Rp ${_formatCurrency(_paymentAmount)} berhasil tercatat di Bapenda Kota Palu.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                  foregroundColor: Colors.black,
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
  Widget _buildRiwayatJukir(BuildContext context, AppState appState) {
    final txList = appState.getJukirTodayTransactions(widget.jukir.id);

    if (txList.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada transaksi hari ini.',
          style: TextStyle(color: Colors.white60),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: txList.length,
      itemBuilder: (context, index) {
        final tx = txList[index];
        return Card(
          color: const Color(0xFF1E293B),
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: tx.vehicleType == 'Mobil' ? Colors.blue.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
              child: Icon(
                tx.vehicleType == 'Mobil' ? Icons.directions_car_rounded : Icons.motorcycle_rounded,
                color: tx.vehicleType == 'Mobil' ? Colors.blueAccent : Colors.orangeAccent,
              ),
            ),
            title: Text(
              tx.plateNumber,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
            ),
            subtitle: Text(
              '${tx.vehicleType} • ${_formatTime(tx.timestamp)}',
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
            trailing: Text(
              'Rp ${_formatCurrency(tx.amount)}',
              style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
        );
      },
    );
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
}
