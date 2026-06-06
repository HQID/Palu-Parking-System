import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/parking_spot.dart';
import '../models/report.dart';
import '../models/transaction.dart';
import '../models/jukir.dart';

class AppState extends ChangeNotifier {
  AppState() {
    initIotServer();
  }

  // Registered Warga accounts
  final List<Map<String, String>> _registeredWarga = [
    {
      'name': 'Warga Palu Mandiri',
      'email': 'warga@palusmartcity.go.id',
      'password': 'password',
    },
  ];
  List<Map<String, String>> get registeredWarga => _registeredWarga;

  // Preloaded Parking Spots
  final List<ParkingSpot> _spots = [
    ParkingSpot(
      id: 'spot-1',
      name: 'Jl. Sam Ratulangi (Kantor Gubernur)',
      streetName: 'Jl. Sam Ratulangi',
      latitude: -0.8912,
      longitude: 119.8750,
      tariffMotor: 2000.0,
      tariffMobil: 5000.0,
      totalSlots: 30,
      occupiedSlots: 12,
      jukirId: 'jk-1',
      jukirName: 'Rahmad',
    ),
    ParkingSpot(
      id: 'spot-2',
      name: 'Jl. Hasanuddin (Pasar Tua)',
      streetName: 'Jl. Hasanuddin',
      latitude: -0.8920,
      longitude: 119.8640,
      tariffMotor: 2000.0,
      tariffMobil: 5000.0,
      totalSlots: 20,
      occupiedSlots: 18,
      jukirId: 'jk-2',
      jukirName: 'Andi',
    ),
    ParkingSpot(
      id: 'spot-3',
      name: 'Jl. Gajah Mada (Pertokoan Emas)',
      streetName: 'Jl. Gajah Mada',
      latitude: -0.8870,
      longitude: 119.8580,
      tariffMotor: 2000.0,
      tariffMobil: 5000.0,
      totalSlots: 25,
      occupiedSlots: 25, // Full
      jukirId: 'jk-3',
      jukirName: 'Faisal',
    ),
    ParkingSpot(
      id: 'spot-4',
      name: 'Jl. Diponegoro (Kawasan Kuliner)',
      streetName: 'Jl. Diponegoro',
      latitude: -0.8960,
      longitude: 119.8590,
      tariffMotor: 3000.0,
      tariffMobil: 6000.0,
      totalSlots: 40,
      occupiedSlots: 15,
      jukirId: 'jk-4',
      jukirName: 'Hendra',
    ),
    ParkingSpot(
      id: 'spot-5',
      name: 'Jl. Jend. Sudirman (Taman Kota)',
      streetName: 'Jl. Jend. Sudirman',
      latitude: -0.8980,
      longitude: 119.8720,
      tariffMotor: 2000.0,
      tariffMobil: 5000.0,
      totalSlots: 15,
      occupiedSlots: 4,
      jukirId: 'jk-5',
      jukirName: 'Rudi',
    ),
  ];

  // Preloaded Jukirs
  final List<ParkingAttendant> _jukirs = [
    ParkingAttendant(
      id: 'jk-1',
      name: 'Rahmad',
      nik: '7271012345670001',
      assignedSpotId: 'spot-1',
      photoUrl:
          'https://images.unsplash.com/photo-1540569014015-19a7be504e3a?w=150',
      qrCodeData: 'QRIS-PALUPARK-JK1',
    ),
    ParkingAttendant(
      id: 'jk-2',
      name: 'Andi',
      nik: '7271045678900002',
      assignedSpotId: 'spot-2',
      photoUrl:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
      qrCodeData: 'QRIS-PALUPARK-JK2',
    ),
    ParkingAttendant(
      id: 'jk-3',
      name: 'Faisal',
      nik: '7271023456780003',
      assignedSpotId: 'spot-3',
      photoUrl:
          'https://images.unsplash.com/photo-1628157582853-a796fa650a6a?w=150',
      qrCodeData: 'QRIS-PALUPARK-JK3',
    ),
    ParkingAttendant(
      id: 'jk-4',
      name: 'Hendra',
      nik: '7271089012345604',
      assignedSpotId: 'spot-4',
      photoUrl:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
      qrCodeData: 'QRIS-PALUPARK-JK4',
    ),
    ParkingAttendant(
      id: 'jk-5',
      name: 'Rudi',
      nik: '7271056789012345',
      assignedSpotId: 'spot-5',
      photoUrl:
          'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
      qrCodeData: 'QRIS-PALUPARK-JK5',
    ),
  ];

  // Preloaded Reports
  final List<ParkingReport> _reports = [
    ParkingReport(
      id: 'rep-1',
      reporterName: 'Warga Palu Lestari',
      description:
          'Ada 4 mobil parkir pararel menghalangi trotoar dan jalur sepeda, membahayakan pejalan kaki.',
      photoUrl:
          'https://csws.fisip.unair.ac.id/wp-content/uploads/2026/04/Screenshot-2026-04-28-105942.jpg',
      latitude: -0.8872,
      longitude: 119.8572,
      streetName: 'Jl. Gajah Mada',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      status: 'Menunggu',
    ),
    ParkingReport(
      id: 'rep-2',
      reporterName: 'Aditya Pratama',
      description:
          'Juru parkir tidak menggunakan seragam resmi, tidak memberikan karcis resmi, dan memaksa tarif Rp 10.000 untuk mobil.',
      photoUrl:
          'https://assets-a1.kompasiana.com/items/album/2024/12/11/parkir-liar-6759850ded64155ea70bf342.jpeg',
      latitude: -0.8925,
      longitude: 119.8635,
      streetName: 'Jl. Hasanuddin',
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      status: 'Diproses',
      assignedOfficer: 'Reza (Dishub)',
    ),
    ParkingReport(
      id: 'rep-3',
      reporterName: 'Siti Rahma',
      description:
          'Parkir liar motor menumpuk berlapis di tikungan jalan, menyebabkan kemacetan parah di jam pulang kantor.',
      photoUrl:
          'https://jurnalpost.com/wp-content/uploads/2024/04/Parkir-Liar.webp',
      latitude: -0.8918,
      longitude: 119.8755,
      streetName: 'Jl. Sam Ratulangi',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      status: 'Selesai',
      assignedOfficer: 'Heri (Dishub)',
      petugasEvidencePhoto:
          'https://sumedangkab.go.id/data/images/featured_image/uploads/berita_20231102011536.jpeg',
      officerNotes:
          'Tindakan penertiban gembok ban dan penilangan telah dilakukan oleh petugas Dishub Kota Palu bersama Satpol PP.',
    ),
  ];

  // Preloaded Transactions (for history & graph calculation)
  final List<ParkingTransaction> _transactions = [
    ParkingTransaction(
      id: 'tx-1',
      parkingSpotId: 'spot-1',
      spotName: 'Jl. Sam Ratulangi (Kantor Gubernur)',
      jukirId: 'jk-1',
      jukirName: 'Rahmad',
      amount: 5000.0,
      vehicleType: 'Mobil',
      plateNumber: 'DN 1234 AM',
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
    ),
    ParkingTransaction(
      id: 'tx-2',
      parkingSpotId: 'spot-2',
      spotName: 'Jl. Hasanuddin (Pasar Tua)',
      jukirId: 'jk-2',
      jukirName: 'Andi',
      amount: 2000.0,
      vehicleType: 'Motor',
      plateNumber: 'DN 9876 YS',
      timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
    ),
    ParkingTransaction(
      id: 'tx-3',
      parkingSpotId: 'spot-3',
      spotName: 'Jl. Gajah Mada (Pertokoan Emas)',
      jukirId: 'jk-3',
      jukirName: 'Faisal',
      amount: 5000.0,
      vehicleType: 'Mobil',
      plateNumber: 'DN 4567 XX',
      timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 20)),
    ),
    ParkingTransaction(
      id: 'tx-4',
      parkingSpotId: 'spot-4',
      spotName: 'Jl. Diponegoro (Kawasan Kuliner)',
      jukirId: 'jk-4',
      jukirName: 'Hendra',
      amount: 3000.0,
      vehicleType: 'Motor',
      plateNumber: 'DN 3321 AA',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    ParkingTransaction(
      id: 'tx-5',
      parkingSpotId: 'spot-1',
      spotName: 'Jl. Sam Ratulangi (Kantor Gubernur)',
      jukirId: 'jk-1',
      jukirName: 'Rahmad',
      amount: 2000.0,
      vehicleType: 'Motor',
      plateNumber: 'DN 4455 BB',
      timestamp: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    ParkingTransaction(
      id: 'tx-6',
      parkingSpotId: 'spot-2',
      spotName: 'Jl. Hasanuddin (Pasar Tua)',
      jukirId: 'jk-2',
      jukirName: 'Andi',
      amount: 5000.0,
      vehicleType: 'Mobil',
      plateNumber: 'DN 8790 CS',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    // Transactions from yesterday
    ParkingTransaction(
      id: 'tx-7',
      parkingSpotId: 'spot-3',
      spotName: 'Jl. Gajah Mada (Pertokoan Emas)',
      jukirId: 'jk-3',
      jukirName: 'Faisal',
      amount: 5000.0,
      vehicleType: 'Mobil',
      plateNumber: 'DN 1111 DD',
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
    ),
    ParkingTransaction(
      id: 'tx-8',
      parkingSpotId: 'spot-4',
      spotName: 'Jl. Diponegoro (Kawasan Kuliner)',
      jukirId: 'jk-4',
      jukirName: 'Hendra',
      amount: 6000.0,
      vehicleType: 'Mobil',
      plateNumber: 'DN 2222 EE',
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 5)),
    ),
    ParkingTransaction(
      id: 'tx-9',
      parkingSpotId: 'spot-5',
      spotName: 'Jl. Jend. Sudirman (Taman Kota)',
      jukirId: 'jk-5',
      jukirName: 'Rudi',
      amount: 2000.0,
      vehicleType: 'Motor',
      plateNumber: 'DN 3333 FF',
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 8)),
    ),
    // Transactions 2 days ago
    ParkingTransaction(
      id: 'tx-10',
      parkingSpotId: 'spot-1',
      spotName: 'Jl. Sam Ratulangi (Kantor Gubernur)',
      jukirId: 'jk-1',
      jukirName: 'Rahmad',
      amount: 12000.0,
      vehicleType: 'Mobil',
      plateNumber: 'DN 4444 GG',
      timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 1)),
    ),
  ];

  // Getters
  List<ParkingSpot> get spots => _spots;
  List<ParkingAttendant> get jukirs => _jukirs;
  List<ParkingReport> get reports => _reports;
  List<ParkingTransaction> get transactions => _transactions;

  // Statistics Calculations
  double get totalPAD {
    return _transactions.fold(0.0, (sum, tx) => sum + tx.amount);
  }

  int get totalTransactionsCount => _transactions.length;
  int get activeReportsCount =>
      _reports.where((r) => r.status != 'Selesai').length;
  int get resolvedReportsCount =>
      _reports.where((r) => r.status == 'Selesai').length;

  double getTodayPAD() {
    final today = DateTime.now();
    return _transactions
        .where(
          (tx) =>
              tx.timestamp.year == today.year &&
              tx.timestamp.month == today.month &&
              tx.timestamp.day == today.day,
        )
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double getJukirTodayEarnings(String jukirId) {
    final today = DateTime.now();
    return _transactions
        .where(
          (tx) =>
              tx.jukirId == jukirId &&
              tx.timestamp.year == today.year &&
              tx.timestamp.month == today.month &&
              tx.timestamp.day == today.day,
        )
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  List<ParkingTransaction> getJukirTodayTransactions(String jukirId) {
    final today = DateTime.now();
    return _transactions
        .where(
          (tx) =>
              tx.jukirId == jukirId &&
              tx.timestamp.year == today.year &&
              tx.timestamp.month == today.month &&
              tx.timestamp.day == today.day,
        )
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  // Warga Actions
  void registerWarga({
    required String name,
    required String email,
    required String password,
  }) {
    _registeredWarga.add({'name': name, 'email': email, 'password': password});
    notifyListeners();
  }

  void addReport({
    required String reporterName,
    required String description,
    required String photoUrl,
    required String streetName,
    required double latitude,
    required double longitude,
  }) {
    final report = ParkingReport(
      id: 'rep-${_reports.length + 1}',
      reporterName: reporterName,
      description: description,
      photoUrl: photoUrl,
      latitude: latitude,
      longitude: longitude,
      streetName: streetName,
      timestamp: DateTime.now(),
      status: 'Menunggu',
    );
    _reports.insert(0, report);
    notifyListeners();
  }

  // Jukir Actions & Verification
  void registerJukir({
    required String name,
    required String nik,
    required String password,
  }) {
    final newJukir = ParkingAttendant(
      id: 'jk-${_jukirs.length + 1}',
      name: name,
      nik: nik,
      assignedSpotId: '', // Unassigned initially
      photoUrl:
          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150', // placeholder
      qrCodeData: '', // No QR code initially
      isVerified: false,
      password: password,
    );
    _jukirs.add(newJukir);
    notifyListeners();
  }

  void verifyJukir(String jukirId, String spotId) {
    final jukirIndex = _jukirs.indexWhere((j) => j.id == jukirId);
    if (jukirIndex != -1) {
      final updatedJukir = _jukirs[jukirIndex].copyWith(
        isVerified: true,
        assignedSpotId: spotId,
        qrCodeData: 'QRIS-PALUPARK-${_jukirs[jukirIndex].id.toUpperCase()}',
      );
      _jukirs[jukirIndex] = updatedJukir;

      // Assign the jukir to the spot
      assignJukirToSpot(jukirId, spotId);
      notifyListeners();
    }
  }

  // Jukir / Simulator Actions
  void processPayment({
    required String spotId,
    required String jukirId,
    required String vehicleType,
    required String plateNumber,
    required double amount,
  }) {
    // 1. Find the parking spot to update occupancy
    final spotIndex = _spots.indexWhere((s) => s.id == spotId);
    if (spotIndex != -1) {
      final spot = _spots[spotIndex];
      // Increment occupied slot simulation (cap at total slots)
      if (spot.occupiedSlots < spot.totalSlots) {
        _spots[spotIndex] = spot.copyWith(
          occupiedSlots: spot.occupiedSlots + 1,
        );
      }
    }

    // 2. Find the jukir name
    final jukir = _jukirs.firstWhere((jk) => jk.id == jukirId);
    final spotName = spotIndex != -1
        ? _spots[spotIndex].name
        : 'Lokasi Parkir Palu';

    // 3. Add transaction
    final tx = ParkingTransaction(
      id: 'tx-${_transactions.length + 1}',
      parkingSpotId: spotId,
      spotName: spotName,
      jukirId: jukirId,
      jukirName: jukir.name,
      amount: amount,
      vehicleType: vehicleType,
      plateNumber: plateNumber.toUpperCase(),
      timestamp: DateTime.now(),
    );
    _transactions.insert(0, tx);
    notifyListeners();
  }

  // Officer / Petugas Actions
  void updateReportStatus(
    String reportId,
    String status, {
    String? evidencePhoto,
    String? notes,
    String? officerName,
  }) {
    final reportIndex = _reports.indexWhere((r) => r.id == reportId);
    if (reportIndex != -1) {
      final report = _reports[reportIndex];
      _reports[reportIndex] = report.copyWith(
        status: status,
        petugasEvidencePhoto: evidencePhoto ?? report.petugasEvidencePhoto,
        officerNotes: notes ?? report.officerNotes,
        assignedOfficer: officerName ?? report.assignedOfficer,
      );
      notifyListeners();
    }
  }

  // Admin Actions - Sync Helper
  void assignJukirToSpot(String jukirId, String spotId) {
    // 1. Clear this jukir from any other spots they were previously assigned to
    for (int i = 0; i < _spots.length; i++) {
      if (_spots[i].jukirId == jukirId && _spots[i].id != spotId) {
        _spots[i] = _spots[i].copyWith(jukirId: '', jukirName: 'Tidak Ada');
      }
    }

    // 2. Clear any other jukir currently assigned to the target spot
    final targetSpotIndex = _spots.indexWhere((s) => s.id == spotId);
    String? oldJukirId;
    if (targetSpotIndex != -1) {
      oldJukirId = _spots[targetSpotIndex].jukirId;
    }

    if (oldJukirId != null && oldJukirId.isNotEmpty && oldJukirId != jukirId) {
      final oldJukirIndex = _jukirs.indexWhere((j) => j.id == oldJukirId);
      if (oldJukirIndex != -1) {
        _jukirs[oldJukirIndex] = _jukirs[oldJukirIndex].copyWith(
          assignedSpotId: '',
        );
      }
    }

    // 3. Set the target spot with this jukir, and update the jukir's assignedSpotId
    final jukirIndex = _jukirs.indexWhere((j) => j.id == jukirId);
    if (jukirIndex != -1 && targetSpotIndex != -1) {
      final jukir = _jukirs[jukirIndex];
      _spots[targetSpotIndex] = _spots[targetSpotIndex].copyWith(
        jukirId: jukir.id,
        jukirName: jukir.name,
      );
      _jukirs[jukirIndex] = jukir.copyWith(assignedSpotId: spotId);
    }
  }

  // Admin Actions - Spot Management
  void addParkingSpot(ParkingSpot spot) {
    _spots.add(spot);
    if (spot.jukirId.isNotEmpty) {
      assignJukirToSpot(spot.jukirId, spot.id);
    }
    notifyListeners();
  }

  void updateParkingSpot(ParkingSpot spot) {
    final index = _spots.indexWhere((s) => s.id == spot.id);
    if (index != -1) {
      _spots[index] = spot;
      if (spot.jukirId.isNotEmpty) {
        assignJukirToSpot(spot.jukirId, spot.id);
      } else {
        // Clear assignment for any jukir pointing to this spot
        for (int i = 0; i < _jukirs.length; i++) {
          if (_jukirs[i].assignedSpotId == spot.id) {
            _jukirs[i] = _jukirs[i].copyWith(assignedSpotId: '');
          }
        }
      }
      notifyListeners();
    }
  }

  void deleteParkingSpot(String id) {
    _spots.removeWhere((s) => s.id == id);
    // Clear assignment for any jukir pointing to this deleted spot
    for (int i = 0; i < _jukirs.length; i++) {
      if (_jukirs[i].assignedSpotId == id) {
        _jukirs[i] = _jukirs[i].copyWith(assignedSpotId: '');
      }
    }
    notifyListeners();
  }

  // Admin Actions - Jukir Management
  void addJukir(ParkingAttendant jukir) {
    _jukirs.add(jukir);
    if (jukir.assignedSpotId.isNotEmpty) {
      assignJukirToSpot(jukir.id, jukir.assignedSpotId);
    }
    notifyListeners();
  }

  void updateJukir(ParkingAttendant jukir) {
    final index = _jukirs.indexWhere((j) => j.id == jukir.id);
    if (index != -1) {
      _jukirs[index] = jukir;
      if (jukir.assignedSpotId.isNotEmpty) {
        assignJukirToSpot(jukir.id, jukir.assignedSpotId);
      } else {
        // Clear assignment for any spot pointing to this jukir
        for (int i = 0; i < _spots.length; i++) {
          if (_spots[i].jukirId == jukir.id) {
            _spots[i] = _spots[i].copyWith(jukirId: '', jukirName: 'Tidak Ada');
          }
        }
      }
      notifyListeners();
    }
  }

  void deleteJukir(String id) {
    _jukirs.removeWhere((j) => j.id == id);
    // Clear assignment for any spot pointing to this deleted jukir
    for (int i = 0; i < _spots.length; i++) {
      if (_spots[i].jukirId == id) {
        _spots[i] = _spots[i].copyWith(jukirId: '', jukirName: 'Tidak Ada');
      }
    }
    notifyListeners();
  }

  // Get daily earnings over last 7 days (mock data helper for chart)
  Map<String, double> getWeeklyPADData() {
    final Map<String, double> data = {};
    final now = DateTime.now();

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateKey = '${date.day}/${date.month}';

      final daySum = _transactions
          .where((tx) {
            return tx.timestamp.year == date.year &&
                tx.timestamp.month == date.month &&
                tx.timestamp.day == date.day;
          })
          .fold(0.0, (sum, tx) => sum + tx.amount);

      data[dateKey] = daySum;
    }
    return data;
  }

  // ==========================================
  // IoT Real-Time Server Configuration
  // ==========================================
  HttpServer? _iotServer;
  bool _isIotServerRunning = false;
  String _iotServerIp = '127.0.0.1';
  final List<Map<String, dynamic>> _iotLogs = [];

  bool get isIotServerRunning => _isIotServerRunning;
  String get iotServerIp => _iotServerIp;
  List<Map<String, dynamic>> get iotLogs => _iotLogs;

  // Initialize server when AppState is instantiated
  void initIotServer() async {
    await detectLocalIp();
    startIoTServer();
  }

  Future<void> detectLocalIp() async {
    try {
      for (var interface in await NetworkInterface.list()) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            _iotServerIp = addr.address;
            return;
          }
        }
      }
    } catch (e) {
      _iotServerIp = '127.0.0.1';
    }
  }

  void startIoTServer() async {
    if (_isIotServerRunning) return;
    try {
      _iotServer = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
      _isIotServerRunning = true;
      notifyListeners();

      _iotServer!.listen((HttpRequest request) {
        final path = request.uri.path;
        final params = request.uri.queryParameters;
        final spotId = params['spotId'] ?? 'spot-1';

        if (path == '/entry') {
          final spotIndex = _spots.indexWhere((s) => s.id == spotId);
          if (spotIndex != -1) {
            final spot = _spots[spotIndex];
            if (spot.occupiedSlots < spot.totalSlots) {
              final newOccupied = spot.occupiedSlots + 1;
              _spots[spotIndex] = spot.copyWith(occupiedSlots: newOccupied);
              _iotLogs.insert(0, {
                'timestamp': DateTime.now(),
                'event': 'MASUK (Entry)',
                'spotName': spot.name,
                'details': 'Slot terisi: $newOccupied/${spot.totalSlots}',
                'status': 'Sukses',
              });
              notifyListeners();
            } else {
              _iotLogs.insert(0, {
                'timestamp': DateTime.now(),
                'event': 'MASUK (Entry)',
                'spotName': spot.name,
                'details':
                    'Gagal: Lahan Parkir Penuh (${spot.occupiedSlots}/${spot.totalSlots})',
                'status': 'Penuh',
              });
              notifyListeners();
            }
          }
          request.response
            ..statusCode = HttpStatus.ok
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode({
                'status': 'success',
                'event': 'entry',
                'spotId': spotId,
              }),
            );
        } else if (path == '/exit') {
          final spotIndex = _spots.indexWhere((s) => s.id == spotId);
          if (spotIndex != -1) {
            final spot = _spots[spotIndex];
            if (spot.occupiedSlots > 0) {
              final newOccupied = spot.occupiedSlots - 1;
              _spots[spotIndex] = spot.copyWith(occupiedSlots: newOccupied);
              _iotLogs.insert(0, {
                'timestamp': DateTime.now(),
                'event': 'KELUAR (Exit)',
                'spotName': spot.name,
                'details': 'Slot terisi: $newOccupied/${spot.totalSlots}',
                'status': 'Sukses',
              });
              notifyListeners();
            } else {
              _iotLogs.insert(0, {
                'timestamp': DateTime.now(),
                'event': 'KELUAR (Exit)',
                'spotName': spot.name,
                'details': 'Gagal: Slot kosong (0/${spot.totalSlots})',
                'status': 'Kosong',
              });
              notifyListeners();
            }
          }
          request.response
            ..statusCode = HttpStatus.ok
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode({
                'status': 'success',
                'event': 'exit',
                'spotId': spotId,
              }),
            );
        } else {
          request.response
            ..statusCode = HttpStatus.notFound
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({'error': 'Not Found'}));
        }
        request.response.close();
      });
    } catch (e) {
      _isIotServerRunning = false;
      _iotLogs.insert(0, {
        'timestamp': DateTime.now(),
        'event': 'SERVER ERROR',
        'spotName': '-',
        'details': 'Gagal menjalankan server: $e',
        'status': 'Error',
      });
      notifyListeners();
    }
  }

  void stopIoTServer() async {
    if (_iotServer != null) {
      await _iotServer!.close(force: true);
      _iotServer = null;
      _isIotServerRunning = false;
      _iotLogs.insert(0, {
        'timestamp': DateTime.now(),
        'event': 'SERVER STOPPED',
        'spotName': '-',
        'details': 'Server IoT dinonaktifkan secara manual',
        'status': 'Offline',
      });
      notifyListeners();
    }
  }

  void clearIotLogs() {
    _iotLogs.clear();
    notifyListeners();
  }
}
