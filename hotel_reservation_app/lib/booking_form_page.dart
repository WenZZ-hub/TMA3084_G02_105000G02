import 'package:material_ui/material_ui.dart';

import 'map_page.dart';
import 'room_list_page.dart';
import 'validators.dart';
import 'ai_page.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkInDate;
  int _guests = 1;
  String _selectedRoom = 'Double';
  bool _breakfastIncluded = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // Navigate to room selection
  void _reserveRoom() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RoomListPage(
          guestName: _nameController.text.trim(),
          checkInDate: _checkInDate!,
          guests: _guests,
          breakfastIncluded: _breakfastIncluded,
        ),
      ),
    );
  }

  // Navigate to AI Assistant
  void _openAI() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AIPage()),
    );
  }

  // Navigate to Hotel Map
  void _openMap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MapPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel Reservation'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Page heading
            Text(
              'Book a Room',
              style: Theme.of(context).textTheme.headlineMedium,
            ),

            const SizedBox(height: 8),

            const Text('Enter your details to reserve a hotel room.'),

            const SizedBox(height: 20),

            // AI Hotel Assistant
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.smart_toy,
                  color: Colors.teal,
                  size: 32,
                ),
                title: const Text('AI Hotel Assistant'),
                subtitle: const Text('Ask Gemini about hotel reservations.'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: _openAI,
              ),
            ),

            const SizedBox(height: 12),

            // Hotel Location Map
            Card(
              child: ListTile(
                leading: const Icon(Icons.map, color: Colors.teal, size: 32),
                title: const Text('Hotel Location Map'),
                subtitle: const Text('Find hotels and view nearby locations.'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: _openMap,
              ),
            ),

            const SizedBox(height: 24),

            // Guest name
            TextFormField(
              controller: _nameController,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(
                labelText: 'Guest Name',
                hintText: 'Enter your full name',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              validator: validateName,
            ),

            const SizedBox(height: 16),

            // Phone number
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                hintText: 'Enter 10 or 11 digits',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
              validator: validatePhone,
            ),

            const SizedBox(height: 16),

            // Check-in date
            FormField<DateTime>(
              validator: validateCheckIn,
              builder: (field) {
                return InkWell(
                  onTap: () async {
                    final selectedDate = await showDatePicker(
                      context: context,
                      initialDate: _checkInDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );

                    if (selectedDate != null) {
                      setState(() {
                        _checkInDate = selectedDate;
                      });

                      field.didChange(selectedDate);
                    }
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Check-in Date',
                      prefixIcon: const Icon(Icons.calendar_today),
                      border: const OutlineInputBorder(),
                      errorText: field.errorText,
                    ),
                    child: Text(
                      _checkInDate == null
                          ? 'Select check-in date'
                          : '${_checkInDate!.day}/'
                                '${_checkInDate!.month}/'
                                '${_checkInDate!.year}',
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // Number of guests
            Text(
              'Number of Guests: $_guests',
              style: Theme.of(context).textTheme.titleMedium,
            ),

            Slider(
              value: _guests.toDouble(),
              min: 1,
              max: 6,
              divisions: 5,
              label: _guests.toString(),
              onChanged: (value) {
                setState(() {
                  _guests = value.round();
                });
              },
            ),

            const SizedBox(height: 16),

            // Room preference
            Text(
              'Preferred Room Type',
              style: Theme.of(context).textTheme.titleMedium,
            ),

            const SizedBox(height: 8),

            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Double', label: Text('Double')),
                ButtonSegment(value: 'King', label: Text('King')),
                ButtonSegment(value: 'Family', label: Text('Family')),
              ],
              selected: {_selectedRoom},
              onSelectionChanged: (selection) {
                setState(() {
                  _selectedRoom = selection.first;
                });
              },
            ),

            const SizedBox(height: 16),

            // Breakfast switch
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Include Breakfast'),
              subtitle: const Text('Add breakfast to your reservation'),
              value: _breakfastIncluded,
              onChanged: (value) {
                setState(() {
                  _breakfastIncluded = value;
                });
              },
            ),

            const SizedBox(height: 8),

            // Hotel policy agreement
            FormField<bool>(
              initialValue: false,
              validator: (value) => validateAgreement(value ?? false),
              builder: (field) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text('I accept the hotel policy'),
                      value: field.value ?? false,
                      onChanged: (value) {
                        field.didChange(value ?? false);
                      },
                    ),

                    if (field.errorText != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(
                          field.errorText!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),

            // Reserve button
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _reserveRoom,
                icon: const Icon(Icons.hotel),
                label: const Text('Reserve Room'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
