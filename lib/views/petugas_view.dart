import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../state/app_state.dart';
import '../models/report.dart';
import 'iot_view.dart';
import '../widgets/placeholder_image.dart';

class PetugasView extends StatefulWidget {
  final String officerName;

  const PetugasView({super.key, required this.officerName});

  @override
  State<PetugasView> createState() => _PetugasViewState();
}

class _PetugasViewState extends State<PetugasView> {
  int _currentIndex = 0;
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Theme.of(context);
    
    // Split reports into active (Menunggu / Diproses) and resolved (Selesai)
    final activeTickets = appState.reports.where((r) => r.status != 'Selesai').toList();
    final resolvedTickets = appState.reports.where((r) => r.status == 'Selesai').toList();

    final List<Widget> pages = [
      _buildTicketList(context, appState, activeTickets, 'Tiket Aktif'),
      _buildTicketList(context, appState, resolvedTickets, 'Riwayat Penindakan'),
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        title: Text(_currentIndex == 0 ? 'Tiket Penertiban' : 'Riwayat Penindakan'),
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            onPressed: () {
              Navigator.pop(context); // Go back to login screen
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
                color: Color(0xFFDC2626), // Dishub Red Accent
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.security_rounded, color: Colors.red.shade700, size: 40),
              ),
              accountName: Text(
                widget.officerName,
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              accountEmail: const Text('Satuan Tugas Dishub Palu', style: TextStyle(color: Colors.white70)),
            ),
            ListTile(
              leading: const Icon(Icons.assignment_rounded, color: Color(0xFFDC2626)),
              title: const Text('Tiket Masuk Aktif', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 0);
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment_turned_in_rounded, color: Color(0xFFDC2626)),
              title: const Text('Riwayat Penindakan Anda', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 1);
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
          selectedItemColor: const Color(0xFFDC2626),
          unselectedItemColor: Colors.grey.shade400,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_rounded),
              label: 'Tiket Masuk',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_turned_in_rounded),
              label: 'Penindakan',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketList(BuildContext context, AppState appState, List<ParkingReport> tickets, String sectionTitle) {
    if (tickets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_turned_in_rounded, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              'Belum ada tiket dalam kategori ini.',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tickets.length,
      itemBuilder: (context, index) {
        final ticket = tickets[index];
        Color statusColor;
        if (ticket.status == 'Selesai') statusColor = Colors.blue.shade700;
        else if (ticket.status == 'Diproses') statusColor = Colors.orange.shade700;
        else statusColor = Colors.red.shade700;

        return Card(
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.02),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade100)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ticket.streetName,
                            style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 16),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ID: ${ticket.id} • ${_formatDateTime(ticket.timestamp)}',
                            style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: statusColor.withOpacity(0.4)),
                      ),
                      child: Text(
                        ticket.status,
                        style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

              // Detail content
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(left: 16, bottom: 16, right: 16),
                    child: PlaceholderImage.report(width: 90, height: 90, filePath: ticket.photoUrl),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16, bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pelapor: ${ticket.reporterName}',
                            style: const TextStyle(color: Color(0xFF1E293B), fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ticket.description,
                            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, height: 1.4),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.gps_fixed, color: Colors.green, size: 12),
                              const SizedBox(width: 4),
                              Text(
                                '${ticket.latitude.toStringAsFixed(4)}, ${ticket.longitude.toStringAsFixed(4)}',
                                style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontFamily: 'monospace'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Officer actions bar (only for active ticket)
              if (ticket.status != 'Selesai') ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (ticket.status == 'Menunggu')
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange.shade700,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () {
                            appState.updateReportStatus(
                              ticket.id,
                              'Diproses',
                              officerName: widget.officerName,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(backgroundColor: Colors.orange.shade800, content: const Text('Tiket diproses. Menuju ke lokasi!')),
                            );
                          },
                          child: const Text('PROSES TIKET'),
                        ),
                      if (ticket.status == 'Diproses') ...[
                        Expanded(
                          child: Text(
                            'Anda sedang memproses...',
                            style: TextStyle(color: Colors.orange.shade800, fontSize: 12, fontStyle: FontStyle.italic, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade700,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () => _showResolveTicketDialog(context, appState, ticket),
                          child: const Text('SELESAI TINDAK'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],

              // Resolution status logs for historical tickets
              if (ticket.status == 'Selesai') ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.check_circle_rounded, color: Colors.blue.shade700, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'Ditindak oleh: ${ticket.assignedOfficer ?? widget.officerName}',
                            style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Catatan Tindak: "${ticket.officerNotes ?? 'Penertiban berhasil'}"',
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontStyle: FontStyle.italic),
                      ),
                      if (ticket.petugasEvidencePhoto != null) ...[
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: PlaceholderImage.evidence(
                            height: 100,
                            width: 180,
                            filePath: ticket.petugasEvidencePhoto,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showResolveTicketDialog(BuildContext context, AppState appState, ParkingReport ticket) {
    final notesController = TextEditingController();
    String selectedEvidenceUrl = 'https://images.unsplash.com/photo-1599819811279-d5ad9cccf838?w=400';
    String? pickedEvidencePath;

    final List<Map<String, String>> mockEvidence = [
      {
        'url': 'https://images.unsplash.com/photo-1599819811279-d5ad9cccf838?w=400',
        'label': 'Derek Mobil Liar',
      },
      {
        'url': 'https://images.unsplash.com/photo-1506719040632-7d5864407b3e?w=400',
        'label': 'Gembok Ban Kendaraan',
      },
      {
        'url': 'https://images.unsplash.com/photo-1510519138101-570d1dca3d66?w=400',
        'label': 'Penempelan Stiker Peringatan',
      },
    ];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Bukti Tindakan Penertiban', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('PILIH BUKTI FOTO TINDAKAN', style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF1F3F9),
                              foregroundColor: const Color(0xFF1E293B),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              elevation: 0,
                            ),
                            onPressed: () async {
                              try {
                                final XFile? image = await _picker.pickImage(
                                  source: ImageSource.camera,
                                  maxWidth: 800,
                                  maxHeight: 800,
                                  imageQuality: 85,
                                );
                                if (image != null) {
                                  setDialogState(() {
                                    pickedEvidencePath = image.path;
                                    selectedEvidenceUrl = image.path;
                                  });
                                }
                              } catch (e) {
                                debugPrint('Error taking photo: $e');
                              }
                            },
                            icon: const Icon(Icons.camera_alt_rounded, color: Colors.green, size: 16),
                            label: const Text('Kamera', style: TextStyle(fontSize: 11)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF1F3F9),
                              foregroundColor: const Color(0xFF1E293B),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              elevation: 0,
                            ),
                            onPressed: () async {
                              try {
                                final XFile? image = await _picker.pickImage(
                                  source: ImageSource.gallery,
                                  maxWidth: 800,
                                  maxHeight: 800,
                                  imageQuality: 85,
                                );
                                if (image != null) {
                                  setDialogState(() {
                                    pickedEvidencePath = image.path;
                                    selectedEvidenceUrl = image.path;
                                  });
                                }
                              } catch (e) {
                                debugPrint('Error selecting photo: $e');
                              }
                            },
                            icon: const Icon(Icons.photo_library_rounded, color: Colors.blue, size: 16),
                            label: const Text('Galeri', style: TextStyle(fontSize: 11)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Picked photo preview or Mock evidence selector
                    if (pickedEvidencePath != null) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F3F9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.green.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.file(
                                File(pickedEvidencePath!),
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Foto Bukti Terpasang!',
                                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 11),
                                  ),
                                  const SizedBox(height: 2),
                                  GestureDetector(
                                    onTap: () {
                                      setDialogState(() {
                                        pickedEvidencePath = null;
                                        selectedEvidenceUrl = mockEvidence[0]['url']!;
                                      });
                                    },
                                    child: const Text(
                                      'Hapus Foto',
                                      style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ] else ...[
                      const Text('Atau pilih contoh tindakan cepat:', style: TextStyle(color: Color(0xFF64748B), fontSize: 9)),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 70,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: mockEvidence.length,
                          itemBuilder: (context, index) {
                            final ev = mockEvidence[index];
                            final isSelected = selectedEvidenceUrl == ev['url'] && pickedEvidencePath == null;
                            return GestureDetector(
                              onTap: () {
                                setDialogState(() {
                                  selectedEvidenceUrl = ev['url']!;
                                  pickedEvidencePath = null;
                                });
                              },
                              child: Container(
                                width: 70,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isSelected ? Colors.blue : Colors.grey.shade200,
                                    width: isSelected ? 2.5 : 1,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      PlaceholderImage.evidence(width: 70, height: 70),
                                      Container(
                                        color: Colors.black45,
                                        alignment: Alignment.bottomCenter,
                                        padding: const EdgeInsets.all(2),
                                        child: Text(
                                          ev['label']!,
                                          style: const TextStyle(color: Colors.white, fontSize: 6, fontWeight: FontWeight.bold),
                                          textAlign: TextAlign.center,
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
                      const SizedBox(height: 12),
                    ],

                    // Resolution notes
                    const Text('LAPORAN / CATATAN TINDAKAN', style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: notesController,
                      maxLines: 3,
                      style: const TextStyle(color: Color(0xFF1E293B), fontSize: 13),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF1F3F9),
                        hintText: 'Tuliskan tindakan yang telah diambil (misal: penilangan, gembok ban, jukir diarahkan, dll)...',
                        hintStyle: const TextStyle(color: Colors.black26, fontSize: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      ),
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
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white),
                  onPressed: () {
                    // Update state to Selesai
                    appState.updateReportStatus(
                      ticket.id,
                      'Selesai',
                      evidencePhoto: selectedEvidenceUrl,
                      notes: notesController.text.isNotEmpty ? notesController.text : 'Penertiban parkir liar berhasil dituntaskan.',
                      officerName: widget.officerName,
                    );

                    Navigator.pop(context); // Close dialog
                    
                    // Show confirmation
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(backgroundColor: Colors.green, content: Text('Tiket laporan diselesaikan & status warga terupdate!')),
                    );
                  },
                  child: const Text('Selesai Penindakan'),
                ),
              ],
            );
          }
        );
      },
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
