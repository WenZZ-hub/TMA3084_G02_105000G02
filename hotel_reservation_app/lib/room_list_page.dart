import 'package:flutter/material.dart';

import 'room_type.dart';

class RoomListPage extends StatefulWidget {
  final String guestName;
  final DateTime checkInDate;
  final int guests;
  final bool breakfastIncluded;

  const RoomListPage({
    super.key,
    required this.guestName,
    required this.checkInDate,
    required this.guests,
    required this.breakfastIncluded,
  });

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  final List<bool> _expanded = List<bool>.filled(roomTypes.length, false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Room')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Booking details
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Booking Details',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text('Guest: ${widget.guestName}'),
                  Text(
                    'Check-in: ${widget.checkInDate.day}/'
                    '${widget.checkInDate.month}/'
                    '${widget.checkInDate.year}',
                  ),
                  Text('Guests: ${widget.guests}'),
                  Text(
                    'Breakfast: ${widget.breakfastIncluded ? "Included" : "Not included"}',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Available rooms
          Text(
            'Available Rooms',
            style: Theme.of(context).textTheme.titleLarge,
          ),

          const SizedBox(height: 8),

          ExpansionPanelList(
            expansionCallback: (index, isExpanded) {
              setState(() {
                _expanded[index] = isExpanded;
              });
            },
            children: List.generate(roomTypes.length, (index) {
              final room = roomTypes[index];

              return ExpansionPanel(
                canTapOnHeader: true,
                headerBuilder: (context, isExpanded) {
                  return ListTile(
                    title: Text(room.name),
                    subtitle: Text(
                      'RM ${room.pricePerNight.toStringAsFixed(2)} / night',
                    ),
                  );
                },
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(room.description),
                      const SizedBox(height: 8),
                      Text(
                        'Price: RM ${room.pricePerNight.toStringAsFixed(2)} per night',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                isExpanded: _expanded[index],
              );
            }),
          ),
        ],
      ),
    );
  }
}
