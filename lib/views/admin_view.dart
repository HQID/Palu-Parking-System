import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../state/app_state.dart';
import '../models/jukir.dart';
import '../models/parking_spot.dart';
import '../models/report.dart';
import 'iot_view.dart';
import '../widgets/placeholder_image.dart';

class AdminView extends StatefulWidget {
  const AdminView({super.key});

  @override
  State<AdminView> createState() => _AdminViewState();
}

class _AdminViewState extends State<AdminView> {
  int _currentIndex = 0;

  // Search/Filters State
  String _spotSearch = '';
  String _jukirSearch = '';

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Theme.of(context);

    final List<Widget> pages = [
      _buildCommandCenter(context, appState),
      _buildKelolaSpot(context, appState),
      _buildKelolaJukir(context, appState),
      _buildMonitoringLaporan(context, appState),
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        title: const Text('Bapenda Command Center'),
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            onPressed: () {
              Navigator.pop(context); // Logout to main login screen
            },
          )
        ],
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: Column(
          children: [
            const UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                color: Color(0xFF5A4FCF), // Purple Primary
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.admin_panel_settings_rounded, color: Color(0xFF5A4FCF), size: 40),
              ),
              accountName: Text(
                'ADMIN BAPENDA',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              accountEmail: Text('admin.bapenda@palukota.go.id', style: TextStyle(color: Colors.white70)),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_rounded, color: Color(0xFF5A4FCF)),
              title: const Text('Dashboard PAD & Laporan', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 0);
              },
            ),
            ListTile(
              leading: const Icon(Icons.pin_drop_rounded, color: Color(0xFF5A4FCF)),
              title: const Text('Kelola Titik Parkir', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 1);
              },
            ),
            ListTile(
              leading: const Icon(Icons.badge_rounded, color: Color(0xFF5A4FCF)),
              title: const Text('Kelola Juru Parkir', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 2);
              },
            ),
            ListTile(
              leading: const Icon(Icons.report_gmailerrorred_rounded, color: Color(0xFF5A4FCF)),
              title: const Text('Monitoring Laporan Warga', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 3);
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
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF5A4FCF),
          unselectedItemColor: Colors.grey.shade400,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Command Center',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.pin_drop_rounded),
              label: 'Titik Parkir',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.badge_rounded),
              label: 'Jukir',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.report_gmailerrorred_rounded),
              label: 'Laporan',
            ),
          ],
        ),
      ),
    );
  }

  // Page 1: CommandCenter Overview + Graph
  Widget _buildCommandCenter(BuildContext context, AppState appState) {
    final weeklyData = appState.getWeeklyPADData();
    final double maxVal = weeklyData.values.fold(10000.0, (max, val) => val > max ? val : max);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF5A4FCF), Color(0xFF8A7CFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF5A4FCF).withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: const Row(
              children: [
                Icon(Icons.security_rounded, color: Colors.white, size: 36),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pemulihan Pendapatan Asli Daerah (PAD)',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Monitoring real-time retribusi perparkiran digital Kota Palu. Menghilangkan kebocoran anggaran akibat parkir liar.',
                        style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.4),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Dashboard Indicators Row
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  title: 'TOTAL PAD (MOCK)',
                  value: 'Rp ${_formatCurrency(appState.totalPAD)}',
                  color: Colors.green.shade700,
                  icon: Icons.monetization_on_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  title: 'TRANSAKSI QRIS',
                  value: '${appState.totalTransactionsCount} Kali',
                  color: const Color(0xFF5A4FCF),
                  icon: Icons.qr_code_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  title: 'TITIK PARKIR RESMI',
                  value: '${appState.spots.length} Area',
                  color: Colors.teal.shade700,
                  icon: Icons.local_parking_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  title: 'TIKET PARLIR AKTIF',
                  value: '${appState.activeReportsCount} Kasus',
                  color: Colors.red.shade700,
                  icon: Icons.warning_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Live Charts Section
          const Text(
            'TREN PENERIMAAN PAD HARIAN (1 MINGGU TERAKHIR)',
            style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
          const SizedBox(height: 12),
          Container(
            height: 220,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade100),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: weeklyData.entries.map((e) {
                final double heightPercent = e.value / maxVal;
                final double height = heightPercent * 130.0 + 10.0; // clamp height

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      e.value > 0 ? '${(e.value / 1000).toStringAsFixed(0)}k' : '0',
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 9),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 24,
                      height: height,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF5A4FCF), Color(0xFF8A7CFF)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(6),
                          topRight: Radius.circular(6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      e.key,
                      style: const TextStyle(color: Color(0xFF1E293B), fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({required String title, required String value, required Color color, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 6,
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
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Icon(icon, color: color.withOpacity(0.7), size: 18),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // Page 2: Manage Spots CRUD
  Widget _buildKelolaSpot(BuildContext context, AppState appState) {
    final filteredSpots = appState.spots.where((s) => s.name.toLowerCase().contains(_spotSearch.toLowerCase()) || s.streetName.toLowerCase().contains(_spotSearch.toLowerCase())).toList();

    return Column(
      children: [
        // Search bar & add button
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  style: const TextStyle(color: Color(0xFF1E293B), fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Cari titik parkir...',
                    hintStyle: const TextStyle(color: Colors.black26, fontSize: 13),
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFFF1F3F9),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                  onChanged: (val) => setState(() => _spotSearch = val),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5A4FCF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _showSpotFormDialog(context, appState),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add),
                    SizedBox(width: 4),
                    Text('Tambah'),
                  ],
                ),
              )
            ],
          ),
        ),

        // List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: filteredSpots.length,
            itemBuilder: (context, index) {
              final spot = filteredSpots[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade100),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.01),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: ListTile(
                  title: Text(spot.name, style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text(
                    'Jukir: ${spot.jukirName} • Slots: ${spot.totalSlots} • Motor: Rp ${spot.tariffMotor.toInt()} / Mobil: Rp ${spot.tariffMobil.toInt()}',
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_rounded, color: Colors.blue, size: 20),
                        onPressed: () => _showSpotFormDialog(context, appState, spot: spot),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_rounded, color: Colors.redAccent, size: 20),
                        onPressed: () => appState.deleteParkingSpot(spot.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        )
      ],
    );
  }

  Future<LatLng?> _showMapPicker(BuildContext context, LatLng initialLatLng) {
    return showDialog<LatLng>(
      context: context,
      builder: (context) {
        LatLng selectedPoint = initialLatLng;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Ketuk Peta untuk Pilih Lokasi', style: TextStyle(color: Color(0xFF1E293B), fontSize: 16, fontWeight: FontWeight.bold)),
              contentPadding: EdgeInsets.zero,
              content: SizedBox(
                width: MediaQuery.of(context).size.width * 0.9,
                height: MediaQuery.of(context).size.height * 0.5,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: initialLatLng,
                      initialZoom: 15.0,
                      maxZoom: 18,
                      minZoom: 10,
                      onTap: (tapPosition, point) {
                        setDialogState(() {
                          selectedPoint = point;
                        });
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                        subdomains: const ['a', 'b', 'c', 'd'],
                        userAgentPackageName: 'com.palu.park_sys',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: selectedPoint,
                            width: 50,
                            height: 50,
                            child: const Icon(
                              Icons.location_on_rounded,
                              color: Colors.redAccent,
                              size: 40,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, null),
                  child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5A4FCF)),
                  onPressed: () => Navigator.pop(context, selectedPoint),
                  child: const Text('Pilih Lokasi'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSpotFormDialog(BuildContext context, AppState appState, {ParkingSpot? spot}) {
    final isEdit = spot != null;
    final nameController = TextEditingController(text: spot?.name ?? '');
    final streetController = TextEditingController(text: spot?.streetName ?? '');
    final motorController = TextEditingController(text: spot?.tariffMotor.toStringAsFixed(0) ?? '2000');
    final mobilController = TextEditingController(text: spot?.tariffMobil.toStringAsFixed(0) ?? '5000');
    final slotsController = TextEditingController(text: spot?.totalSlots.toString() ?? '20');
    String jukirId = spot?.jukirId ?? (appState.jukirs.isNotEmpty ? appState.jukirs.first.id : '');
    double latitude = spot?.latitude ?? -0.8917;
    double longitude = spot?.longitude ?? 119.8707;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(isEdit ? 'Edit Titik Parkir' : 'Tambah Titik Parkir', style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildFormTextField(label: 'Nama Area', controller: nameController),
                    const SizedBox(height: 12),
                    _buildFormTextField(label: 'Jalan Utama', controller: streetController),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _buildFormTextField(label: 'Tarif Motor', controller: motorController, isNumber: true)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildFormTextField(label: 'Tarif Mobil', controller: mobilController, isNumber: true)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildFormTextField(label: 'Total Slot Kapasitas', controller: slotsController, isNumber: true),
                    if (isEdit) ...[
                      const SizedBox(height: 12),
                      const Text('Petugas Jukir Terpilih', style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F3F9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            dropdownColor: Colors.white,
                            value: jukirId.isNotEmpty ? jukirId : null,
                            style: const TextStyle(color: Color(0xFF1E293B), fontSize: 14),
                            onChanged: (val) {
                              if (val != null) {
                                setDialogState(() {
                                  jukirId = val;
                                });
                              }
                            },
                            items: appState.jukirs.map((j) {
                              return DropdownMenuItem(value: j.id, child: Text(j.name));
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Text('Koordinat Lokasi (Peta)', style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F3F9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Lat: ${latitude.toStringAsFixed(6)}\nLng: ${longitude.toStringAsFixed(6)}',
                              style: const TextStyle(color: Colors.green, fontSize: 11, fontFamily: 'monospace', fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF5A4FCF),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () async {
                            final LatLng? result = await _showMapPicker(context, LatLng(latitude, longitude));
                            if (result != null) {
                              setDialogState(() {
                                latitude = result.latitude;
                                longitude = result.longitude;
                              });
                            }
                          },
                          icon: const Icon(Icons.map_rounded, size: 14),
                          label: const Text('Pilih Peta', style: TextStyle(fontSize: 11)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5A4FCF)),
                  onPressed: () {
                    final selectedJukir = appState.jukirs.firstWhere(
                      (j) => j.id == jukirId,
                      orElse: () => ParkingAttendant(id: '', name: 'Tidak Ada', nik: '', assignedSpotId: '', photoUrl: '', qrCodeData: ''),
                    );

                    final newSpot = ParkingSpot(
                      id: spot?.id ?? 'spot-${appState.spots.length + 1}',
                      name: nameController.text,
                      streetName: streetController.text,
                      latitude: latitude,
                      longitude: longitude,
                      tariffMotor: double.tryParse(motorController.text) ?? 2000.0,
                      tariffMobil: double.tryParse(mobilController.text) ?? 5000.0,
                      totalSlots: int.tryParse(slotsController.text) ?? 20,
                      occupiedSlots: spot?.occupiedSlots ?? 0,
                      jukirId: isEdit ? selectedJukir.id : '',
                      jukirName: isEdit ? selectedJukir.name : 'Belum Ada',
                    );

                    if (isEdit) {
                      appState.updateParkingSpot(newSpot);
                    } else {
                      appState.addParkingSpot(newSpot);
                    }

                    Navigator.pop(context);
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildFormTextField({required String label, required TextEditingController controller, bool isNumber = false}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Color(0xFF1E293B), fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
        filled: true,
        fillColor: const Color(0xFFF1F3F9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }

  // Page 3: Manage Jukirs CRUD & verification dashboard
  Widget _buildKelolaJukir(BuildContext context, AppState appState) {
    final filteredJukirs = appState.jukirs.where((j) => j.name.toLowerCase().contains(_jukirSearch.toLowerCase()) || j.nik.contains(_jukirSearch)).toList();

    return Column(
      children: [
        // Search & Add
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  style: const TextStyle(color: Color(0xFF1E293B), fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Cari jukir...',
                    hintStyle: const TextStyle(color: Colors.black26, fontSize: 13),
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFFF1F3F9),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                  onChanged: (val) => setState(() => _jukirSearch = val),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5A4FCF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _showJukirFormDialog(context, appState),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add),
                    SizedBox(width: 4),
                    Text('Tambah'),
                  ],
                ),
              )
            ],
          ),
        ),

        // List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: filteredJukirs.length,
            itemBuilder: (context, index) {
              final jukir = filteredJukirs[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade100),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.01),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: ListTile(
                  leading: PlaceholderAvatar(
                    name: jukir.name,
                    radius: 20,
                  ),
                  title: Text(jukir.name, style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text(
                    jukir.isVerified 
                        ? 'NIK: ${jukir.nik} • QR: ${jukir.qrCodeData}'
                        : 'NIK: ${jukir.nik} • [BELUM VERIFIKASI]',
                    style: TextStyle(
                      color: jukir.isVerified ? const Color(0xFF64748B) : Colors.orange.shade800, 
                      fontSize: 11,
                      fontWeight: jukir.isVerified ? FontWeight.normal : FontWeight.bold,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!jukir.isVerified) ...[
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () => _showVerifyJukirDialog(context, appState, jukir),
                          child: const Text('Verifikasi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ] else ...[
                        IconButton(
                          icon: const Icon(Icons.edit_rounded, color: Colors.blue, size: 20),
                          onPressed: () => _showJukirFormDialog(context, appState, jukir: jukir),
                        ),
                      ],
                      IconButton(
                        icon: const Icon(Icons.delete_rounded, color: Colors.redAccent, size: 20),
                        onPressed: () => appState.deleteJukir(jukir.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        )
      ],
    );
  }

  void _showVerifyJukirDialog(BuildContext context, AppState appState, ParkingAttendant jukir) {
    String selectedSpotId = appState.spots.isNotEmpty ? appState.spots.first.id : '';
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Verifikasi Juru Parkir', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Tentukan lokasi penugasan resmi untuk jukir ${jukir.name} agar akun aktif dan QRIS Pembayaran E-Parking dapat digenerate.',
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  const Text('Pilih Lokasi Titik Parkir:', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F3F9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        dropdownColor: Colors.white,
                        value: selectedSpotId.isNotEmpty ? selectedSpotId : null,
                        style: const TextStyle(color: Color(0xFF1E293B), fontSize: 14),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              selectedSpotId = val;
                            });
                          }
                        },
                        items: appState.spots.map((s) {
                          return DropdownMenuItem(value: s.id, child: Text(s.streetName));
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (selectedSpotId.isNotEmpty) {
                      appState.verifyJukir(jukir.id, selectedSpotId);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.green,
                          content: Text('Jukir ${jukir.name} berhasil diverifikasi di spot tersebut!'),
                        ),
                      );
                    }
                  },
                  child: const Text('Verifikasi'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showJukirFormDialog(BuildContext context, AppState appState, {ParkingAttendant? jukir}) {
    final isEdit = jukir != null;
    final nameController = TextEditingController(text: jukir?.name ?? '');
    final nikController = TextEditingController(text: jukir?.nik ?? '');
    String spotId = jukir?.assignedSpotId ?? (appState.spots.isNotEmpty ? appState.spots.first.id : '');

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(isEdit ? 'Edit Juru Parkir' : 'Tambah Juru Parkir', style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildFormTextField(label: 'Nama Lengkap', controller: nameController),
                  const SizedBox(height: 12),
                  _buildFormTextField(label: 'NIK Dishub', controller: nikController, isNumber: true),
                  const SizedBox(height: 12),
                  const Text('Lokasi Penugasan', style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F3F9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        dropdownColor: Colors.white,
                        value: spotId.isNotEmpty ? spotId : null,
                        style: const TextStyle(color: Color(0xFF1E293B), fontSize: 14),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              spotId = val;
                            });
                          }
                        },
                        items: appState.spots.map((s) {
                          return DropdownMenuItem(value: s.id, child: Text(s.streetName));
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5A4FCF)),
                  onPressed: () {
                    final newJukir = ParkingAttendant(
                      id: jukir?.id ?? 'jk-${appState.jukirs.length + 1}',
                      name: nameController.text,
                      nik: nikController.text,
                      assignedSpotId: spotId,
                      photoUrl: jukir?.photoUrl ?? 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
                      qrCodeData: jukir?.qrCodeData ?? 'QRIS-PALUPARK-${jukir?.id ?? (appState.jukirs.length + 1)}',
                      isVerified: jukir?.isVerified ?? true,
                    );

                    if (isEdit) {
                      appState.updateJukir(newJukir);
                    } else {
                      appState.addJukir(newJukir);
                    }

                    Navigator.pop(context);
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Page 4: Citizen Reports Monitoring List
  Widget _buildMonitoringLaporan(BuildContext context, AppState appState) {
    final reports = appState.reports;

    if (reports.isEmpty) {
      return const Center(
        child: Text('Belum ada laporan dari warga.', style: TextStyle(color: Color(0xFF64748B))),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reports.length,
      itemBuilder: (context, index) {
        final report = reports[index];
        Color statusColor;
        if (report.status == 'Selesai') statusColor = Colors.blue.shade700;
        else if (report.status == 'Diproses') statusColor = Colors.orange.shade700;
        else statusColor = Colors.red.shade700;

        return Card(
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.01),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade100)),
          child: ListTile(
            leading: PlaceholderImage.report(width: 48, height: 48, borderRadius: 8, filePath: report.photoUrl),
            title: Text(report.streetName, style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
            subtitle: Text(
              report.description,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                border: Border.all(color: statusColor.withOpacity(0.4)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                report.status,
                style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
            onTap: () => _showReportDetailDialog(context, report),
          ),
        );
      },
    );
  }

  void _showReportDetailDialog(BuildContext context, ParkingReport report) {
    showDialog(
      context: context,
      builder: (context) {
        Color statusColor;
        if (report.status == 'Selesai') statusColor = Colors.blue.shade700;
        else if (report.status == 'Diproses') statusColor = Colors.orange.shade700;
        else statusColor = Colors.red.shade700;

        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Detail Tiket Laporan', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: statusColor.withOpacity(0.4)),
                      ),
                      child: Text(report.status, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(report.streetName, style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 18)),
                const Divider(color: Color(0xFFE2E8F0), height: 16),

                // Report Photo
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: PlaceholderImage.report(width: double.infinity, height: 180, filePath: report.photoUrl),
                ),
                const SizedBox(height: 12),

                // Reporter details
                const Text('PELAPOR:', style: TextStyle(color: Color(0xFF64748B), fontSize: 9, fontWeight: FontWeight.bold)),
                Text(report.reporterName, style: const TextStyle(color: Color(0xFF1E293B), fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),

                const Text('DESKRIPSI:', style: TextStyle(color: Color(0xFF64748B), fontSize: 9, fontWeight: FontWeight.bold)),
                Text(report.description, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                const SizedBox(height: 8),

                const Text('KOORDINAT GPS:', style: TextStyle(color: Color(0xFF64748B), fontSize: 9, fontWeight: FontWeight.bold)),
                Text(
                  'Lat: ${report.latitude.toStringAsFixed(6)}, Lon: ${report.longitude.toStringAsFixed(6)}',
                  style: const TextStyle(color: Colors.green, fontSize: 12, fontFamily: 'monospace', fontWeight: FontWeight.bold),
                ),
                
                // Timeline evidence if complete
                if (report.status == 'Selesai') ...[
                  const Divider(color: Color(0xFFE2E8F0), height: 24),
                  const Text('BUKTI PENERTIBAN PETUGAS:', style: TextStyle(color: Color(0xFF64748B), fontSize: 9, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  if (report.petugasEvidencePhoto != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: PlaceholderImage.evidence(width: double.infinity, height: 130, filePath: report.petugasEvidencePhoto),
                    ),
                  const SizedBox(height: 6),
                  Text('Catatan: "${report.officerNotes ?? 'Selesai ditertibkan'}"', style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontStyle: FontStyle.italic)),
                ]
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5A4FCF)),
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            )
          ],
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
}
