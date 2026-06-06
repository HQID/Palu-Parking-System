import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/parking_spot.dart';
import '../state/app_state.dart';
import '../widgets/palu_map_widget.dart';
import 'iot_view.dart';
import '../widgets/placeholder_image.dart';

class WargaView extends StatefulWidget {
  const WargaView({super.key});

  @override
  State<WargaView> createState() => _WargaViewState();
}

class _WargaViewState extends State<WargaView> {
  int _currentIndex = 0;

  // Form Fields State
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Warga Palu Mandiri');
  final _descriptionController = TextEditingController();
  final _streetController = TextEditingController(text: 'Jl. Sam Ratulangi');
  String _selectedPhotoUrl = 'https://images.unsplash.com/photo-1605281317010-fe5fed93f402?w=400';
  final ImagePicker _picker = ImagePicker();
  String? _pickedFilePath;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _pickedFilePath = image.path;
          _selectedPhotoUrl = image.path;
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }
  
  // Geotagging simulation state based on selected street
  double _simulatedLat = -0.8912;
  double _simulatedLon = 119.8750;

  final List<Map<String, String>> _mockPhotos = [
    {
      'url': 'https://images.unsplash.com/photo-1605281317010-fe5fed93f402?w=400',
      'label': 'Mobil Parkir Liar di Trotoar',
    },
    {
      'url': 'https://images.unsplash.com/photo-1517486808906-6ca8b3f04846?w=400',
      'label': 'Jukir Liar Tanpa Atribut Resmi',
    },
    {
      'url': 'https://images.unsplash.com/photo-1558981806-ec527fa84c39?w=400',
      'label': 'Motor Berlapis di Jalur Sepeda',
    },
    {
      'url': 'https://images.unsplash.com/photo-1506015391300-4802dc74de2e?w=400',
      'label': 'Mobil Parkir Menghalangi Halte Bus',
    },
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _streetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    final List<Widget> pages = [
      _buildBeranda(context, appState),
      _buildGISMap(context),
      _buildFormLapor(context, appState),
      _buildStatusLaporan(context, appState),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        title: Text(_getAppBarTitle()),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_rounded, color: Colors.tealAccent),
            onPressed: () {},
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
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.tealAccent.shade400,
                child: const Icon(Icons.person, color: Colors.black, size: 40),
              ),
              accountName: Text(
                _nameController.text,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: const Text('warga.palu@smartcity.go.id'),
            ),
            ListTile(
              leading: const Icon(Icons.home_rounded, color: Colors.white70),
              title: const Text('Beranda', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 0);
              },
            ),
            ListTile(
              leading: const Icon(Icons.map_rounded, color: Colors.white70),
              title: const Text('Peta GIS Lokasi Parkir', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 1);
              },
            ),
            ListTile(
              leading: const Icon(Icons.report_problem_rounded, color: Colors.white70),
              title: const Text('Lapor Parkir Liar', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 2);
              },
            ),
            ListTile(
              leading: const Icon(Icons.history_rounded, color: Colors.white70),
              title: const Text('Status Laporan Saya', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 3);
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
            const Spacer(),
            const Divider(color: Colors.white10),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
              title: const Text('Keluar / Ganti Role', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context); // Close drawer
                Navigator.pop(context); // Go back to login
              },
            ),
            const SizedBox(height: 16),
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
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF1E293B),
        selectedItemColor: Colors.tealAccent.shade400,
        unselectedItemColor: Colors.white60,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_rounded),
            label: 'Peta GIS',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.report_problem_rounded),
            label: 'Lapor',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            label: 'Laporan',
          ),
        ],
      ),
    );
  }

  String _getAppBarTitle() {
    switch (_currentIndex) {
      case 0:
        return 'Beranda Warga';
      case 1:
        return 'Peta GIS Parkir Palu';
      case 2:
        return 'Lapor Pelanggaran Parkir';
      case 3:
        return 'Status Laporan';
      default:
        return 'Smart Parking';
    }
  }

  // Page 1: Beranda Warga
  Widget _buildBeranda(BuildContext context, AppState appState) {
    final activeReports = appState.reports.where((r) => r.reporterName == _nameController.text || r.reporterName == 'Warga Palu Lestari').toList();
    final resolvedReports = activeReports.where((r) => r.status == 'Selesai').length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal.shade800, const Color(0xFF1E293B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.tealAccent.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Halo Warga Palu!',
                        style: TextStyle(color: Colors.tealAccent, fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Bantu Bapenda & Dishub Palu Berantas Parkir Liar!',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Laporkan jukir liar atau parkir liar seketika lewat menu Lapor. Pendapatan retribusi yang transparan membantu membangun Kota Palu.',
                        style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Action Options Grid
          const Text(
            'LAYANAN UTAMA',
            style: TextStyle(color: Colors.white60, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildBerandaCard(
                  icon: Icons.map_rounded,
                  title: 'Cari Parkir Resmi',
                  description: 'Temukan spot parkir berizin di peta GIS Palu.',
                  color: Colors.tealAccent,
                  onTap: () => setState(() => _currentIndex = 1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildBerandaCard(
                  icon: Icons.report_gmailerrorred_rounded,
                  title: 'Lapor Parkir Liar',
                  description: 'Kirim laporan dengan bukti foto & geotagging.',
                  color: Colors.redAccent,
                  onTap: () => setState(() => _currentIndex = 2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // User Statistics Card
          const Text(
            'STATISTIK LAPORAN ANDA',
            style: TextStyle(color: Colors.white60, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn(
                  count: '${activeReports.length}',
                  label: 'Total Laporan',
                  color: Colors.white,
                ),
                Container(width: 1, height: 40, color: Colors.white10),
                _buildStatColumn(
                  count: '${activeReports.where((r) => r.status == 'Menunggu').length}',
                  label: 'Menunggu',
                  color: Colors.redAccent,
                ),
                Container(width: 1, height: 40, color: Colors.white10),
                _buildStatColumn(
                  count: '${activeReports.where((r) => r.status == 'Diproses').length}',
                  label: 'Diproses',
                  color: Colors.orangeAccent,
                ),
                Container(width: 1, height: 40, color: Colors.white10),
                _buildStatColumn(
                  count: '$resolvedReports',
                  label: 'Selesai',
                  color: Colors.blueAccent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Educational Card: Kenapa Retribusi Penting?
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B).withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: Colors.tealAccent, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'E-Parking QRIS Mengamankan PAD',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Setiap kali Anda membayar parkir secara digital via QRIS ke jukir resmi, dana langsung masuk ke kas daerah (PAD) Palu secara transparan 100%, menghindarkan kebocoran pungli.',
                        style: TextStyle(color: Colors.white60, fontSize: 11, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBerandaCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 145),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: const TextStyle(color: Colors.white60, fontSize: 10, height: 1.3),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn({required String count, required String label, required Color color}) {
    return Column(
      children: [
        Text(
          count,
          style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 11),
        ),
      ],
    );
  }

  // Page 2: Peta GIS
  Widget _buildGISMap(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    return PaluMapWidget(
      spots: appState.spots,
      reports: appState.reports,
    );
  }

  Future<Map<String, dynamic>?> _showWargaMapPicker(BuildContext context, AppState appState, LatLng initialLatLng) {
    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        LatLng selectedPoint = initialLatLng;
        ParkingSpot? selectedSpot;
        
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final List<Marker> markers = [];
            
            // Add official spots as green markers
            for (final spot in appState.spots) {
              final isCurrentSelectedSpot = selectedSpot != null && selectedSpot!.id == spot.id;
              markers.add(
                Marker(
                  point: LatLng(spot.latitude, spot.longitude),
                  width: isCurrentSelectedSpot ? 55 : 45,
                  height: isCurrentSelectedSpot ? 55 : 45,
                  child: GestureDetector(
                    onTap: () {
                      setDialogState(() {
                        selectedPoint = LatLng(spot.latitude, spot.longitude);
                        selectedSpot = spot;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isCurrentSelectedSpot ? Colors.greenAccent : Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: isCurrentSelectedSpot ? 3 : 1.5),
                        boxShadow: const [
                          BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2)),
                        ],
                      ),
                      child: const Icon(Icons.local_parking_rounded, color: Colors.white, size: 22),
                    ),
                  ),
                ),
              );
            }
            
            // Add a marker for custom tapped point if we are not snapped to a spot
            final isSnapped = selectedSpot != null && 
                             selectedSpot!.latitude == selectedPoint.latitude && 
                             selectedSpot!.longitude == selectedPoint.longitude;
            if (!isSnapped) {
              markers.add(
                Marker(
                  point: selectedPoint,
                  width: 50,
                  height: 50,
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: Colors.redAccent,
                    size: 42,
                  ),
                ),
              );
            }
            
            return AlertDialog(
              backgroundColor: const Color(0xFF1E293B),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Pilih Lokasi Kejadian', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    isSnapped 
                      ? 'Menempel pada titik parkir resmi' 
                      : 'Ketuk peta untuk lokasi bebas',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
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
                          selectedSpot = null;
                        });
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                        subdomains: const ['a', 'b', 'c', 'd'],
                        userAgentPackageName: 'com.palu.park_sys',
                      ),
                      MarkerLayer(markers: markers),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, null),
                  child: const Text('Batal', style: TextStyle(color: Colors.white60)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                  onPressed: () {
                    Navigator.pop(context, {
                      'latlng': selectedPoint,
                      'spotName': selectedSpot?.streetName ?? selectedSpot?.name,
                    });
                  },
                  child: const Text('Pilih Lokasi Ini'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Page 3: Form Lapor
  Widget _buildFormLapor(BuildContext context, AppState appState) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.1),
                border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.report_problem_rounded, color: Colors.redAccent, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pelaporan Berbasis Geotagging GPS',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Sistem otomatis melampirkan lokasi koordinat GPS Palu saat laporan diajukan guna mempermudah Satpol PP/Dishub menindak langsung.',
                          style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.3),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Reporter Name (Dummy prefilled)
            const Text('NAMA PELAPOR', style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF1E293B),
                prefixIcon: const Icon(Icons.person, color: Colors.white54),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              validator: (val) => val == null || val.isEmpty ? 'Nama tidak boleh kosong' : null,
            ),
            const SizedBox(height: 16),

            // Street Location selection
            const Text('LOKASI JALAN (KOTA PALU)', style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _streetController,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFF1E293B),
                      prefixIcon: const Icon(Icons.location_on_rounded, color: Colors.redAccent, size: 20),
                      hintText: 'Nama Jalan / Area',
                      hintStyle: const TextStyle(color: Colors.white30, fontSize: 13),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    validator: (val) => val == null || val.isEmpty ? 'Lokasi jalan tidak boleh kosong' : null,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    final Map<String, dynamic>? result = await _showWargaMapPicker(
                      context, 
                      appState, 
                      LatLng(_simulatedLat, _simulatedLon)
                    );
                    if (result != null) {
                      final LatLng latlng = result['latlng'] as LatLng;
                      final String? spotName = result['spotName'] as String?;
                      setState(() {
                        _simulatedLat = latlng.latitude;
                        _simulatedLon = latlng.longitude;
                        if (spotName != null && spotName.isNotEmpty) {
                          _streetController.text = spotName;
                        }
                      });
                    }
                  },
                  icon: const Icon(Icons.map_rounded, size: 16),
                  label: const Text('Buka Peta', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Mock Geotag info
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF131C2E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.gps_fixed_rounded, color: Colors.greenAccent, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'GPS Geotagged: Lat: ${_simulatedLat.toStringAsFixed(6)}, Lon: ${_simulatedLon.toStringAsFixed(6)} (Palu City)',
                    style: const TextStyle(color: Colors.white70, fontSize: 10, fontFamily: 'monospace'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Select simulated photo
            const Text('BUKTI FOTO PELANGGARAN', style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E293B),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_rounded, color: Colors.redAccent),
                    label: const Text('Kamera', style: TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E293B),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_rounded, color: Colors.blueAccent),
                    label: const Text('Galeri', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Picked Photo Preview or Simulation selection
            if (_pickedFilePath != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF131C2E),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.greenAccent.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(_pickedFilePath!),
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Foto Berhasil Dipilih!',
                            style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Foto ini akan dikirim sebagai bukti laporan Anda.',
                            style: TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _pickedFilePath = null;
                                _selectedPhotoUrl = _mockPhotos[0]['url']!;
                              });
                            },
                            child: const Text(
                              'Hapus Foto',
                              style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ] else ...[
              const Text('Atau pilih contoh simulasi foto:', style: TextStyle(color: Colors.white30, fontSize: 11)),
              const SizedBox(height: 6),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _mockPhotos.length,
                  itemBuilder: (context, index) {
                    final photo = _mockPhotos[index];
                    final isSelected = _selectedPhotoUrl == photo['url'] && _pickedFilePath == null;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedPhotoUrl = photo['url']!;
                          _pickedFilePath = null;
                        });
                      },
                      child: Container(
                        width: 100,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? Colors.redAccent : Colors.white10,
                            width: isSelected ? 3 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              PlaceholderImage.report(width: 100, height: 100),
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  color: Colors.black.withOpacity(0.3),
                                ),
                                alignment: Alignment.bottomCenter,
                                padding: const EdgeInsets.all(4),
                                child: Text(
                                  photo['label']!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Violation details
            const Text('DESKRIPSI / KETERANGAN LAPORAN', style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF1E293B),
                hintText: 'Tuliskan rincian kejadian pelanggaran, plat nomor kendaraan (jika ada), atau keluhan Anda...',
                hintStyle: const TextStyle(color: Colors.white30, fontSize: 13),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              validator: (val) => val == null || val.isEmpty ? 'Deskripsi tidak boleh kosong' : null,
            ),
            const SizedBox(height: 24),

            // Submit Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  appState.addReport(
                    reporterName: _nameController.text,
                    description: _descriptionController.text,
                    photoUrl: _selectedPhotoUrl,
                    streetName: _streetController.text,
                    latitude: _simulatedLat,
                    longitude: _simulatedLon,
                  );

                  // Show success snackbar
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: Colors.green,
                      content: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.white),
                          const SizedBox(width: 8),
                          Text('Laporan di ${_streetController.text} Berhasil Dikirim!'),
                        ],
                      ),
                    ),
                  );

                  // Reset fields and redirect to status view
                  _descriptionController.clear();
                  setState(() {
                    _pickedFilePath = null;
                    _selectedPhotoUrl = _mockPhotos[0]['url']!;
                    _streetController.text = 'Jl. Sam Ratulangi';
                    _simulatedLat = -0.8912;
                    _simulatedLon = 119.8750;
                    _currentIndex = 3; // Go to reports list
                  });
                }
              },
              child: const Text(
                'KIRIM LAPORAN SEKARANG',
                style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Page 4: Status Laporan Warga
  Widget _buildStatusLaporan(BuildContext context, AppState appState) {
    // Show only reports submitted by "Warga Palu Mandiri" or "Warga Palu Lestari"
    final userReports = appState.reports
        .where((r) => r.reporterName == _nameController.text || r.reporterName == 'Warga Palu Lestari')
        .toList();

    if (userReports.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada laporan yang dikirim.',
          style: TextStyle(color: Colors.white60),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: userReports.length,
      itemBuilder: (context, index) {
        final report = userReports[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.streetName,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ID: ${report.id} • ${_formatDateTime(report.timestamp)}',
                          style: const TextStyle(color: Colors.white54, fontSize: 11),
                        ),
                      ],
                    ),
                    _buildStatusChip(report.status),
                  ],
                ),
              ),

              // Image & details
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(left: 16, bottom: 16, right: 16),
                    child: PlaceholderImage.report(width: 100, height: 100, filePath: report.photoUrl),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16, bottom: 16),
                      child: Text(
                        report.description,
                        style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),

              // Action / Officer update (timeline)
              if (report.status != 'Menunggu') ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: const Color(0xFF131C2E),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            report.status == 'Selesai' ? Icons.check_circle_rounded : Icons.cached_rounded,
                            color: report.status == 'Selesai' ? Colors.blue : Colors.orange,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            report.status == 'Selesai' ? 'Tindakan Selesai Penertiban' : 'Petugas Sedang Menuju Lokasi',
                            style: TextStyle(
                              color: report.status == 'Selesai' ? Colors.blue : Colors.orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Petugas Ditugaskan: ${report.assignedOfficer ?? 'Petugas Dishub'}',
                        style: const TextStyle(color: Colors.white60, fontSize: 11),
                      ),
                      if (report.status == 'Selesai' && report.officerNotes != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Catatan Petugas: "${report.officerNotes}"',
                          style: const TextStyle(color: Colors.white70, fontSize: 12, fontStyle: FontStyle.italic),
                        ),
                        if (report.petugasEvidencePhoto != null) ...[
                          const SizedBox(height: 12),
                          const Text('Bukti Foto Penertiban:', style: TextStyle(color: Colors.white54, fontSize: 10)),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: PlaceholderImage.evidence(
                              height: 120,
                              width: 200,
                              filePath: report.petugasEvidencePhoto,
                            ),
                          ),
                        ]
                      ],
                    ],
                  ),
                )
              ]
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    if (status == 'Selesai') color = Colors.blue;
    else if (status == 'Diproses') color = Colors.orange;
    else color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
