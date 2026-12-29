import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  int? _selectedRoomIndex;
  bool _isSaving = false;

  Future<void> _confirmBooking() async {
    if (_selectedRoomIndex == null || _isSaving) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please login first.')));
      return;
    }

    final room = roomTypes[_selectedRoomIndex!];

    setState(() {
      _isSaving = true;
    });

    try {
      await FirebaseFirestore.instance.collection('reservations').add({
        'userId': user.uid,
        'guestName': widget.guestName,
        'hotelName': 'Borneo Hotel',
        'roomName': room.name,
        'checkInDate': Timestamp.fromDate(widget.checkInDate),
        'guests': widget.guests,
        'breakfastIncluded': widget.breakfastIncluded,
        'pricePerNight': room.pricePerNight,
        'totalPrice': room.pricePerNight,
        'status': 'confirmed',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Booking Confirmed!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Your reservation has been saved successfully!'),
              const SizedBox(height: 12),
              Text('Guest: ${widget.guestName}'),
              Text('Room: ${room.name}'),
              Text('Guests: ${widget.guests}'),
              Text(
                'Price: RM ${room.pricePerNight.toStringAsFixed(2)} / night',
              ),
              Text(
                'Breakfast: ${widget.breakfastIncluded ? "Included" : "Not included"}',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Booking failed: ${e.message}')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('An error occurred: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Room')),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
                      const SizedBox(height: 12),

                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedRoomIndex = index;
                          });
                        },
                        child: Text(
                          _selectedRoomIndex == index
                              ? 'Selected'
                              : 'Select This Room',
                        ),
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

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton.icon(
          onPressed: _selectedRoomIndex == null || _isSaving
              ? null
              : _confirmBooking,
          icon: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.hotel),
          label: Text(_isSaving ? 'Saving Booking...' : 'Confirm Booking'),
        ),
      ),
    );
  }
}
