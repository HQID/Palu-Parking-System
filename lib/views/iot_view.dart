import 'package:flutter/material.dart';

class IoTView extends StatelessWidget {
  const IoTView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        title: const Text('Monitoring IoT'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.teal.shade900.withOpacity(0.4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.tealAccent.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildPulsingDot(),
                      const SizedBox(width: 8),
                      const Text(
                        'STATUS: TAHAP PENGEMBANGAN',
                        style: TextStyle(
                          color: Colors.tealAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Fitur Monitoring Hardware IoT Kota Palu sedang dalam tahap perancangan teknis. Sistem akan terintegrasi langsung dengan sensor fisik di lapangan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Hardware Architecture Mock
            const Text(
              'ARSITEKTUR PERANGKAT KERAS (ROADMAP)',
              style: TextStyle(
                color: Colors.white60,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),

            // Card list for features
            _buildIoTFeatureCard(
              icon: Icons.developer_board_rounded,
              title: 'Integrasi Mikrokontroler ESP32',
              description: 'Modul ESP32-WROOM sebagai gateway pemrosesan data sensor di lapangan yang terhubung ke jaringan internet via Wi-Fi/GSM Router untuk mengirim status ke dashboard pusat.',
              features: ['Koneksi HTTP POST/MQTT', 'Konsumsi Daya Rendah', 'Auto-recovery Jaringan'],
            ),
            const SizedBox(height: 16),

            _buildIoTFeatureCard(
              icon: Icons.settings_input_antenna_rounded,
              title: 'Deteksi Slot Parkir Kosong (Ultrasonic)',
              description: 'Pemasangan Sensor Ultrasonic HC-SR04 di setiap kap slot parkir resmi Jl. Sam Ratulangi dan Gajah Mada untuk memetakan ketersediaan lahan secara real-time di Peta GIS warga.',
              features: ['Indikator Lampu LED Hijau/Merah', 'Deteksi Akurasi Jarak < 3 Meter', 'Update Interval 3 Detik'],
            ),
            const SizedBox(height: 16),

            _buildIoTFeatureCard(
              icon: Icons.videocam_rounded,
              title: 'Kamera AI Deteksi Zona Terlarang',
              description: 'Kamera CCTV berbasis Computer Vision (AI) dipasang di persimpangan rawan (seperti Jl. Hasanuddin) untuk mendeteksi plat nomor dan jenis kendaraan yang berhenti di area dilarang parkir (S Coret).',
              features: ['Pengenalan Plat Nomor (ANPR)', 'Trigger Notifikasi Pelanggaran', 'Rekam Bukti Foto Otomatis'],
            ),
            const SizedBox(height: 16),

            _buildIoTFeatureCard(
              icon: Icons.add_alert_rounded,
              title: 'Alarm Parkir Liar Otomatis',
              description: 'Jika kendaraan dideteksi parkir di trotoar atau zona dilarang selama lebih dari 3 menit, sistem IoT akan mengaktifkan speaker suara peringatan dan lampu rotator di tiang jalan.',
              features: ['Pengeras Suara Peringatan Aktif', 'Lampu Rotator LED Strobo', 'Koneksi Langsung ke Dishub Palu'],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPulsingDot() {
    return Container(
      width: 10,
      height: 10,
      decoration: const BoxDecoration(
        color: Colors.tealAccent,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.tealAccent,
            blurRadius: 6,
            spreadRadius: 2,
          )
        ],
      ),
    );
  }

  Widget _buildIoTFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required List<String> features,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.tealAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.tealAccent, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: const TextStyle(color: Colors.white70, fontSize: 11.5, height: 1.4),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: features.map((feat) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  feat,
                  style: const TextStyle(color: Colors.tealAccent, fontSize: 9, fontWeight: FontWeight.bold),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
