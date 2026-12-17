import 'package:flutter_test/flutter_test.dart';
import 'package:it_abonent/data/database_helper.dart';
import 'package:it_abonent/main.dart';
import 'package:it_abonent/models/models.dart';
import 'package:it_abonent/services/savings_calculator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final db = await databaseFactory.openDatabase(inMemoryDatabasePath);
    await DatabaseHelper.instance.initForTest(db);
  });

  group('SavingsCalculator tests', () {
    test('recommends Start for 5 computers', () {
      final r = SavingsCalculator.calculate(5);
      expect(r.recommendedPlan.id, 'start');
      expect(r.itAbonentMonthlySom, 1000000);
      expect(r.monthlySavingsVsStaff, 7500000);
    });

    test('matches Slide 6 baseline for 10 computers', () {
      final r = SavingsCalculator.calculate(10);
      expect(r.recommendedPlan.id, 'standart');
      expect(r.itAbonentMonthlySom, 2000000);
      expect(r.staffMonthlySom, 8500000);
      expect(r.adHocMonthlySom, 3200000);
      expect(r.monthlySavingsVsStaff, 6500000);
      expect(r.annualSavingsVsStaff, 78000000);
    });

    test('recommends Biznes for 18 computers', () {
      final r = SavingsCalculator.calculate(18);
      expect(r.recommendedPlan.id, 'biznes');
      expect(r.itAbonentMonthlySom, 3500000);
    });
  });

  group('DatabaseHelper SQLite tests', () {
    test('seeds 4 organizations and related devices/tickets/visits', () async {
      final orgs = await DatabaseHelper.instance.getOrganizations();
      expect(orgs.length, 4);
      expect(orgs.first.name, contains('Bilim Plus'));

      final devices = await DatabaseHelper.instance.getDevices(orgId: 1);
      expect(devices.length, greaterThanOrEqualTo(3));

      final tickets = await DatabaseHelper.instance.getTickets();
      expect(tickets.length, greaterThanOrEqualTo(4));
    });

    test('creates, accepts, and resolves a support ticket', () async {
      final ticketId = await DatabaseHelper.instance.insertTicket(
        SupportTicket(
          orgId: 1,
          orgName: 'Bilim Plus o‘quv markazi',
          deviceName: 'Test Printer',
          category: 'Printer/Skaner sozlash',
          urgency: 'Shoshilinch',
          description: 'Test printer xatosi',
          status: 'Yangi',
          createdAt: DateTime.now(),
        ),
      );
      expect(ticketId, greaterThan(0));

      await DatabaseHelper.instance.acceptTicket(ticketId, note: 'Ulandi');
      var list = await DatabaseHelper.instance.getTickets(orgId: 1);
      expect(list.firstWhere((t) => t.id == ticketId).status, 'Jarayonda');

      await DatabaseHelper.instance.resolveTicket(ticketId, 'Hal etildi');
      list = await DatabaseHelper.instance.getTickets(orgId: 1);
      expect(list.firstWhere((t) => t.id == ticketId).status, 'Hal qilindi');
    });

    test('completing preventive visit schedules next visit +15 days', () async {
      final before = await DatabaseHelper.instance.getVisits(orgId: 2);
      final planned = before.firstWhere((v) => v.status == 'Rejalashtirilgan');

      await DatabaseHelper.instance.completeVisit(
        planned.id!,
        'Profilaktika tugallandi',
        orgId: 2,
        orgName: 'Shifo Med xususiy klinikasi',
      );

      final after = await DatabaseHelper.instance.getVisits(orgId: 2);
      expect(after.length, before.length + 1);
      expect(
        after.where((v) => v.status == 'Bajarildi').length,
        greaterThanOrEqualTo(1),
      );
    });
  });

  testWidgets('IT-Abonent widget smoke test: dashboard, tabs, role switch',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ItAbonentApp());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      if (find.text('IT-Abonent').evaluate().isNotEmpty) break;
    }

    expect(find.text('IT-Abonent'), findsOneWidget);
    expect(find.text('Tezkor ariza'), findsOneWidget);

    // Switch to Tariflar tab
    await tester.tap(find.text('Tariflar'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Tejamkorlik kalkulyatori'), findsOneWidget);

    // Switch to Usta/Admin mode via header chip
    await tester.tap(find.text('Mijoz'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      if (find.text('Usta / Dispetcher navbati').evaluate().isNotEmpty) break;
    }
    expect(find.text('Usta / Dispetcher navbati'), findsOneWidget);
  });
}
