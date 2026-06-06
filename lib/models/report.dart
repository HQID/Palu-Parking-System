class ParkingReport {
  final String id;
  final String reporterName;
  final String description;
  final String photoUrl;
  final double latitude;
  final double longitude;
  final String streetName;
  final DateTime timestamp;
  String status; // 'Menunggu', 'Diproses', 'Selesai'
  String? petugasEvidencePhoto;
  String? officerNotes;
  String? assignedOfficer;

  ParkingReport({
    required this.id,
    required this.reporterName,
    required this.description,
    required this.photoUrl,
    required this.latitude,
    required this.longitude,
    required this.streetName,
    required this.timestamp,
    required this.status,
    this.petugasEvidencePhoto,
    this.officerNotes,
    this.assignedOfficer,
  });

  ParkingReport copyWith({
    String? id,
    String? reporterName,
    String? description,
    String? photoUrl,
    double? latitude,
    double? longitude,
    String? streetName,
    DateTime? timestamp,
    String? status,
    String? petugasEvidencePhoto,
    String? officerNotes,
    String? assignedOfficer,
  }) {
    return ParkingReport(
      id: id ?? this.id,
      reporterName: reporterName ?? this.reporterName,
      description: description ?? this.description,
      photoUrl: photoUrl ?? this.photoUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      streetName: streetName ?? this.streetName,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      petugasEvidencePhoto: petugasEvidencePhoto ?? this.petugasEvidencePhoto,
      officerNotes: officerNotes ?? this.officerNotes,
      assignedOfficer: assignedOfficer ?? this.assignedOfficer,
    );
  }
}
