import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

class IoTView extends StatefulWidget {
  const IoTView({super.key});

  @override
  State<IoTView> createState() => _IoTViewState();
}

class _IoTViewState extends State<IoTView> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  String _selectedSpotId = 'spot-1';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Theme.of(context);

    // Target spot for IoT demo
    final iotSpot = appState.spots.firstWhere(
      (s) => s.id == _selectedSpotId,
      orElse: () => appState.spots.first,
    );

    final String serverUrl = 'http://${appState.iotServerIp}:8080';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        title: const Text(
          'Monitoring IoT Real-Time',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              appState.detectLocalIp();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Server Status Card
            Card(
              color: Colors.white,
              elevation: 2,
              shadowColor: Colors.black.withOpacity(0.04),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade100),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            AnimatedBuilder(
                              animation: _pulseController,
                              builder: (context, child) {
                                return Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: appState.isIotServerRunning
                                        ? Colors.green
                                        : Colors.grey,
                                    shape: BoxShape.circle,
                                    boxShadow: appState.isIotServerRunning
                                        ? [
                                            BoxShadow(
                                              color: Colors.green.withOpacity(0.5 * _pulseController.value),
                                              blurRadius: 8,
                                              spreadRadius: 4,
                                            )
                                          ]
                                        : [],
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 8),
                            Text(
                              appState.isIotServerRunning
                                  ? 'SERVER AKTIF (LISTENING)'
                                  : 'SERVER NON-AKTIF',
                              style: TextStyle(
                                color: appState.isIotServerRunning
                                    ? Colors.green.shade700
                                    : Colors.grey.shade600,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        // Server control switch
                        Transform.scale(
                          scale: 0.85,
                          child: Switch(
                            value: appState.isIotServerRunning,
                            activeColor: const Color(0xFF5A4FCF),
                            onChanged: (val) {
                              if (val) {
                                appState.startIoTServer();
                              } else {
                                appState.stopIoTServer();
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    const Text(
                      'URL ENDPOINT UNTUK ESP32:',
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.link_rounded, color: Color(0xFF5A4FCF), size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SelectableText(
                              serverUrl,
                              style: const TextStyle(
                                color: Color(0xFF1E293B),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy_rounded, color: Color(0xFF64748B), size: 20),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: serverUrl));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Endpoint URL berhasil disalin!'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Hubungkan ESP32 Anda ke jaringan Wi-Fi yang sama, kemudian kirim GET request ke:\n• $serverUrl/entry?spotId=${iotSpot.id} (Masuk)\n• $serverUrl/exit?spotId=${iotSpot.id} (Keluar)',
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 11, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Spot Selector Dropdown Card
            Card(
              color: Colors.white,
              elevation: 2,
              shadowColor: Colors.black.withOpacity(0.04),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade100),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: DropdownButtonHideUnderline(
                  child: DropdownButtonFormField<String>(
                    value: _selectedSpotId,
                    decoration: const InputDecoration(
                      labelText: 'PILIH TITIK PARKIR MONITORING',
                      labelStyle: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.pin_drop_rounded, color: Color(0xFF5A4FCF)),
                    ),
                    icon: const Icon(Icons.arrow_drop_down_rounded, color: Color(0xFF64748B)),
                    isExpanded: true,
                    style: const TextStyle(
                      color: Color(0xFF1E293B),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    items: appState.spots.map((spot) {
                      return DropdownMenuItem<String>(
                        value: spot.id,
                        child: Text(
                          spot.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (newId) {
                      if (newId != null) {
                        setState(() {
                          _selectedSpotId = newId;
                        });
                      }
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Live Spot Capacity Card
            Card(
              color: Colors.white,
              elevation: 2,
              shadowColor: Colors.black.withOpacity(0.04),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade100),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5A4FCF).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.local_parking_rounded, color: Color(0xFF5A4FCF)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'TITIK PARKIR TARGET INTEGRASI',
                                style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                iotSpot.name,
                                style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Kapasitas Terisi: ${iotSpot.occupiedSlots} / ${iotSpot.totalSlots} Slot',
                          style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        Text(
                          '${((iotSpot.occupiedSlots / iotSpot.totalSlots) * 100).toStringAsFixed(0)}%',
                          style: TextStyle(
                            color: iotSpot.isFull ? Colors.red : const Color(0xFF5A4FCF),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: iotSpot.occupiedSlots / iotSpot.totalSlots,
                        minHeight: 10,
                        backgroundColor: Colors.grey.shade100,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          iotSpot.isFull ? Colors.red : const Color(0xFF5A4FCF),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStatIndicator('Tersedia', '${iotSpot.availableSlots}', Colors.green),
                        _buildStatIndicator('Tarif Motor', 'Rp ${iotSpot.tariffMotor.toInt()}', Colors.amber.shade700),
                        _buildStatIndicator('Tarif Mobil', 'Rp ${iotSpot.tariffMobil.toInt()}', Colors.blue),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Live Activity Logs Card
            Card(
              color: Colors.white,
              elevation: 2,
              shadowColor: Colors.black.withOpacity(0.04),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade100),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.receipt_long_rounded, color: Color(0xFF64748B), size: 20),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'LOG AKTIVITAS SENSOR (LIVE)',
                            style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (appState.iotLogs.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              appState.clearIotLogs();
                            },
                            style: TextButton.styleFrom(
                              minimumSize: Size.zero,
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Clear', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (appState.iotLogs.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Column(
                          children: [
                            Icon(Icons.hourglass_empty_rounded, size: 40, color: Colors.grey.shade300),
                            const SizedBox(height: 12),
                            Text(
                              'Menunggu aktivitas dari sensor ESP32...',
                              style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: appState.iotLogs.length,
                        separatorBuilder: (context, index) => Divider(color: Colors.grey.shade100),
                        itemBuilder: (context, index) {
                          final log = appState.iotLogs[index];
                          final DateTime time = log['timestamp'] as DateTime;
                          final String formattedTime =
                              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}';

                          Color statusColor = Colors.grey;
                          if (log['status'] == 'Sukses') {
                            statusColor = Colors.green;
                          } else if (log['status'] == 'Penuh' || log['status'] == 'Kosong') {
                            statusColor = Colors.orange;
                          } else if (log['status'] == 'Error') {
                            statusColor = Colors.red;
                          }

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  formattedTime,
                                  style: const TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 11,
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            log['event'] ?? '',
                                            style: const TextStyle(
                                              color: Color(0xFF1E293B),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: statusColor.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              log['status'] ?? '',
                                              style: TextStyle(
                                                color: statusColor,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 9,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        log['details'] ?? '',
                                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatIndicator(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 9, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              value,
              style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
      ],
    );
  }
}
