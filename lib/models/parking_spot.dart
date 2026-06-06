class ParkingSpot {
  final String id;
  final String name;
  final String streetName;
  final double latitude;
  final double longitude;
  final double tariffMotor;
  final double tariffMobil;
  int totalSlots;
  int occupiedSlots;
  final String jukirId;
  final String jukirName;

  ParkingSpot({
    required this.id,
    required this.name,
    required this.streetName,
    required this.latitude,
    required this.longitude,
    required this.tariffMotor,
    required this.tariffMobil,
    required this.totalSlots,
    required this.occupiedSlots,
    required this.jukirId,
    required this.jukirName,
  });

  int get availableSlots => totalSlots - occupiedSlots;
  bool get isFull => availableSlots <= 0;

  ParkingSpot copyWith({
    String? id,
    String? name,
    String? streetName,
    double? latitude,
    double? longitude,
    double? tariffMotor,
    double? tariffMobil,
    int? totalSlots,
    int? occupiedSlots,
    String? jukirId,
    String? jukirName,
  }) {
    return ParkingSpot(
      id: id ?? this.id,
      name: name ?? this.name,
      streetName: streetName ?? this.streetName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      tariffMotor: tariffMotor ?? this.tariffMotor,
      tariffMobil: tariffMobil ?? this.tariffMobil,
      totalSlots: totalSlots ?? this.totalSlots,
      occupiedSlots: occupiedSlots ?? this.occupiedSlots,
      jukirId: jukirId ?? this.jukirId,
      jukirName: jukirName ?? this.jukirName,
    );
  }
}
