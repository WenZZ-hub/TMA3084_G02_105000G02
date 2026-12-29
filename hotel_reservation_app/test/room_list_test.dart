import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hotel_reservation_app/room_list_page.dart';
import 'package:hotel_reservation_app/room_type.dart';

void main() {
  Widget createTestApp() {
    return MaterialApp(
      home: RoomListPage(
        guestName: 'Mohd Eizwandie',
        checkInDate: DateTime(2026, 12, 10),
        guests: 2,
        breakfastIncluded: true,
      ),
    );
  }

  group('Room List Widget Tests', () {
    testWidgets('displays booking details and available rooms', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Choose Your Room'), findsOneWidget);
      expect(find.text('Booking Details'), findsOneWidget);

      expect(find.text('Guest: Mohd Eizwandie'), findsOneWidget);

      expect(find.text('Check-in: 10/12/2026'), findsOneWidget);

      expect(find.text('Guests: 2'), findsOneWidget);

      expect(find.text('Breakfast: Included'), findsOneWidget);

      expect(find.text('Available Rooms'), findsOneWidget);

      for (final room in roomTypes) {
        expect(find.text(room.name), findsOneWidget);

        expect(
          find.text('RM ${room.pricePerNight.toStringAsFixed(2)} / night'),
          findsOneWidget,
        );
      }
    });

    testWidgets('expands room panel to display description', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      final room = roomTypes.first;

      final panelFinder = find.byType(ExpansionPanelList);

      // Initially, the first panel should be collapsed.
      var panelList = tester.widget<ExpansionPanelList>(panelFinder);

      expect(panelList.children.first.isExpanded, false);

      // Tap the first room to expand it.
      await tester.tap(find.text(room.name).first);
      await tester.pumpAndSettle();

      panelList = tester.widget<ExpansionPanelList>(panelFinder);

      // Verify that the panel is expanded.
      expect(panelList.children.first.isExpanded, true);

      // Verify room description and price.
      expect(find.text(room.description), findsOneWidget);

      expect(
        find.text(
          'Price: RM ${room.pricePerNight.toStringAsFixed(2)} per night',
        ),
        findsOneWidget,
      );
    });
  });
}
