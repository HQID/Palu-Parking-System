import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/parking_spot.dart';
import '../models/report.dart';

class PaluMapWidget extends StatefulWidget {
  final List<ParkingSpot> spots;
  final List<ParkingReport> reports;
  final Function(ParkingSpot)? onSpotTapped;
  final Function(ParkingReport)? onReportTapped;

  const PaluMapWidget({
    super.key,
    required this.spots,
    required this.reports,
    this.onSpotTapped,
    this.onReportTapped,
  });

  @override
  State<PaluMapWidget> createState() => _PaluMapWidgetState();
}

class _PaluMapWidgetState extends State<PaluMapWidget> {
  // Center of Palu City
  static const LatLng _paluCenter = LatLng(-0.8917, 119.8707);

  List<Marker> _buildMarkers() {
    final List<Marker> markers = [];

    // Add parking spot markers (green)
    for (final spot in widget.spots) {
      markers.add(
        Marker(
          point: LatLng(spot.latitude, spot.longitude),
          width: 45,
          height: 45,
          child: GestureDetector(
            onTap: () {
              if (widget.onSpotTapped != null) {
                widget.onSpotTapped!(spot);
              } else {
                _showSpotDetails(context, spot);
              }
            },
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                ],
              ),
              child: const Icon(Icons.local_parking_rounded, color: Colors.white, size: 24),
            ),
          ),
        ),
      );
    }

    // Add report markers (red/orange/blue based on status)
    for (final report in widget.reports) {
      Color markerColor;
      IconData iconData;
      switch (report.status) {
        case 'Menunggu':
          markerColor = Colors.red;
          iconData = Icons.warning_rounded;
          break;
        case 'Diproses':
          markerColor = Colors.orange;
          iconData = Icons.engineering_rounded;
          break;
        case 'Selesai':
          markerColor = Colors.blue;
          iconData = Icons.check_circle_rounded;
          break;
        default:
          markerColor = Colors.red;
          iconData = Icons.warning_rounded;
      }

      markers.add(
        Marker(
          point: LatLng(report.latitude, report.longitude),
          width: 40,
          height: 40,
          child: GestureDetector(
            onTap: () {
              if (widget.onReportTapped != null) {
                widget.onReportTapped!(report);
              } else {
                _showReportDetails(context, report);
              }
            },
            child: Container(
              decoration: BoxDecoration(
                color: markerColor,
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                ],
              ),
              child: Icon(iconData, color: Colors.white, size: 20),
            ),
          ),
        ),
      );
    }

    return markers;
  }

  void _showSpotDetails(BuildContext context, ParkingSpot spot) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(spot.name, style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Jalan: ${spot.streetName}', style: const TextStyle(color: Color(0xFF64748B))),
            const SizedBox(height: 8),
            Text('Tarif Motor: Rp ${spot.tariffMotor.toInt()}', style: const TextStyle(color: Color(0xFF64748B))),
            Text('Tarif Mobil: Rp ${spot.tariffMobil.toInt()}', style: const TextStyle(color: Color(0xFF64748B))),
            const SizedBox(height: 8),
            Text('Kapasitas: ${spot.occupiedSlots}/${spot.totalSlots} Terisi', style: const TextStyle(color: Color(0xFF64748B))),
            Text('Jukir Tugas: ${spot.jukirName}', style: const TextStyle(color: Color(0xFF64748B))),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: Color(0xFF5A4FCF), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showReportDetails(BuildContext context, ParkingReport report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Laporan Pelanggaran', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Jalan: ${report.streetName}', style: const TextStyle(color: Color(0xFF64748B))),
            const SizedBox(height: 8),
            Text('Keterangan: ${report.description}', style: const TextStyle(color: Color(0xFF64748B))),
            const SizedBox(height: 8),
            Text('Status: ${report.status}', style: TextStyle(color: report.status == 'Selesai' ? Colors.blue.shade700 : (report.status == 'Diproses' ? Colors.orange.shade700 : Colors.red.shade700), fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: Color(0xFF5A4FCF), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Legend bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          color: Colors.white,
          child: Row(
            children: [
              _buildLegendItem(Colors.green, 'Parkir Resmi'),
              const SizedBox(width: 16),
              _buildLegendItem(Colors.red, 'Menunggu'),
              const SizedBox(width: 16),
              _buildLegendItem(Colors.orange, 'Diproses'),
              const SizedBox(width: 16),
              _buildLegendItem(Colors.blue, 'Selesai'),
            ],
          ),
        ),

        // OpenStreetMap (OSM) Map
        Expanded(
          child: FlutterMap(
            options: const MapOptions(
              initialCenter: _paluCenter,
              initialZoom: 14.5,
              maxZoom: 18,
              minZoom: 10,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.palu.park_sys',
              ),
              MarkerLayer(
                markers: _buildMarkers(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
