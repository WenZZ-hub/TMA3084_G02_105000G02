class RoomType {
  final String name;
  final String description;
  final double pricePerNight;

  const RoomType({
    required this.name,
    required this.description,
    required this.pricePerNight,
  });
}

// Available hotel rooms.
const List<RoomType> roomTypes = [
  RoomType(
    name: 'Double Room',
    description: 'Comfortable room for two guests.',
    pricePerNight: 180.00,
  ),
  RoomType(
    name: 'King Room',
    description: 'Spacious room with a king-size bed.',
    pricePerNight: 240.00,
  ),
  RoomType(
    name: 'Family Room',
    description: 'Large room suitable for families.',
    pricePerNight: 260.00,
  ),
];
