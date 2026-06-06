class ParkingAttendant {
  final String id;
  final String name;
  final String nik;
  final String assignedSpotId;
  final String photoUrl;
  final String qrCodeData;

  ParkingAttendant({
    required this.id,
    required this.name,
    required this.nik,
    required this.assignedSpotId,
    required this.photoUrl,
    required this.qrCodeData,
  });

  ParkingAttendant copyWith({
    String? id,
    String? name,
    String? nik,
    String? assignedSpotId,
    String? photoUrl,
    String? qrCodeData,
  }) {
    return ParkingAttendant(
      id: id ?? this.id,
      name: name ?? this.name,
      nik: nik ?? this.nik,
      assignedSpotId: assignedSpotId ?? this.assignedSpotId,
      photoUrl: photoUrl ?? this.photoUrl,
      qrCodeData: qrCodeData ?? this.qrCodeData,
    );
  }
}
