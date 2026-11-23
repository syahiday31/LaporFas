class LocationSelection {
  final double latitude;
  final double longitude;
  final String? address;

  const LocationSelection({
    required this.latitude,
    required this.longitude,
    this.address,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationSelection &&
          latitude == other.latitude &&
          longitude == other.longitude &&
          address == other.address;

  @override
  int get hashCode => Object.hash(latitude, longitude, address);
}
