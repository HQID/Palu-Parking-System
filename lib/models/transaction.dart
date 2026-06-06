class ParkingTransaction {
  final String id;
  final String parkingSpotId;
  final String spotName;
  final String jukirId;
  final String jukirName;
  final double amount;
  final String vehicleType; // 'Motor' or 'Mobil'
  final String plateNumber;
  final DateTime timestamp;

  ParkingTransaction({
    required this.id,
    required this.parkingSpotId,
    required this.spotName,
    required this.jukirId,
    required this.jukirName,
    required this.amount,
    required this.vehicleType,
    required this.plateNumber,
    required this.timestamp,
  });
}
