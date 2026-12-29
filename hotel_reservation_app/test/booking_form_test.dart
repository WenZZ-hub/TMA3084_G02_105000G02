
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';

void main() {
  Widget createTestApp() {
    return const MaterialApp(
      home: BookingFormPage(),
    );
  }

  Future<void> prepareScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createTestApp());
    await tester.pumpAndSettle();
  }

  Future<void> tapReserveButton(WidgetTester tester) async {
    final button = find.byWidgetPredicate(
      (widget) =>
          widget is ElevatedButton && widget.onPressed != null,
    );

    expect(button, findsOneWidget);

    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Future<void> enterGuestDetails(
    WidgetTester tester, {
    required String name,
    required String phone,
  }) async {
    await tester.enterText(
      find.byType(TextFormField).first,
      name,
    );

    await tester.enterText(
      find.byType(TextFormField).last,
      phone,
    );

    await tester.pumpAndSettle();
  }

  group('Booking Form Widget Tests', () {
    // AC1: Empty form validation
    testWidgets('AC1: displays all errors when form is empty',
        (tester) async {
      await prepareScreen(tester);

      await tapReserveButton(tester);

      expect(find.text('Please enter your name'), findsOneWidget);
      expect(
        find.text('Please enter your phone number'),
        findsOneWidget,
      );
      expect(
        find.text('Choose a check-in date'),
        findsOneWidget,
      );
      expect(
        find.text('Please accept the hotel policy'),
        findsOneWidget,
      );
    });

    // AC2: Invalid phone number
    testWidgets('AC2: rejects phone number with fewer than 10 digits',
        (tester) async {
      await prepareScreen(tester);

      await enterGuestDetails(
        tester,
        name: 'Wandie',
        phone: '012345678',
      );

      await tapReserveButton(tester);

      expect(
        find.text('Use 10 or 11 digits, numbers only'),
        findsOneWidget,
      );
    });

    // AC3: Short guest name
    testWidgets('AC3: rejects name with fewer than 3 characters',
        (tester) async {
      await prepareScreen(tester);

      await enterGuestDetails(
        tester,
        name: 'AB',
        phone: '0123456789',
      );

      await tapReserveButton(tester);

      expect(
        find.text('Name must have at least 3 characters'),
        findsOneWidget,
      );
    });

    // AC4: Valid reservation
    testWidgets('AC4: opens room page with valid booking details',
        (tester) async {
      await prepareScreen(tester);

      await enterGuestDetails(
        tester,
        name: 'Mohd Eizwandie',
        phone: '0123456789',
      );

      // Select check-in date.
      await tester.tap(find.text('Select check-in date'));
      await tester.pumpAndSettle();

      expect(find.byType(DatePickerDialog), findsOneWidget);

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Accept hotel policy.
      final policyCheckbox = find.byType(CheckboxListTile);
      expect(policyCheckbox, findsOneWidget);

      await tester.tap(policyCheckbox);
      await tester.pumpAndSettle();

      // Submit reservation.
      await tapReserveButton(tester);

      expect(find.text('Choose Your Room'), findsOneWidget);
      expect(
        find.textContaining('Mohd Eizwandie'),
        findsOneWidget,
      );
    });

    // AC5: Error disappears after correcting name.
    testWidgets('AC5: clears name error after valid input',
        (tester) async {
      await prepareScreen(tester);

      final nameField = find.byType(TextFormField).first;

      await tester.enterText(nameField, 'AB');
      await tapReserveButton(tester);

      expect(
        find.text('Name must have at least 3 characters'),
        findsOneWidget,
      );

      await tester.enterText(nameField, 'ABC');
      await tester.pumpAndSettle();

      expect(
        find.text('Name must have at least 3 characters'),
        findsNothing,
      );
    });
  });
}
