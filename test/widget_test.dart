// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sairam_linkup/data/mock_data.dart';
import 'package:sairam_linkup/main.dart';
import 'package:sairam_linkup/models/models.dart';
import 'package:sairam_linkup/providers/app_provider.dart';

void main() {
  testWidgets('Sairam LinkUp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => DemoProvider()),
          ChangeNotifierProvider(create: (_) => AnnouncementProvider()),
          ChangeNotifierProvider(create: (_) => EventProvider()),
          ChangeNotifierProvider(create: (_) => OpportunityProvider()),
          ChangeNotifierProvider(create: (_) => PeopleProvider()),
        ],
        child: const SairamLinkUpApp(),
      ),
    );

    expect(find.byType(SairamLinkUpApp), findsOneWidget);
  });

  test('CCE students are sorted in ascending order and faculty include HOD', () {
    final cceStudents = mockPeople
        .where((p) => p.department == Department.cce && p.role == UserRole.student)
        .map((p) => p.name)
        .toList();

    final sortedStudents = List<String>.from(cceStudents)
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    expect(cceStudents.length, 21);
    expect(cceStudents, orderedEquals(sortedStudents));
    expect(cceStudents.contains('Tanusree K'), isTrue);

    final cceFaculty = mockPeople
        .where((p) => p.department == Department.cce && p.role == UserRole.staff)
        .toList();

    expect(cceFaculty.length, 8);
    expect(cceFaculty.first.name, 'Dr. Pachhaiammal Priya');
    expect(cceFaculty.first.title, contains('HOD'));
  });

  test('Login as Tanusree K selects CCE student account', () {
    final demo = DemoProvider();
    final ok = demo.loginWithCredentials(
      email: 'tanusree.k@sairam.edu.in',
      password: 'sairam123',
      role: UserRole.student,
    );

    expect(ok, isTrue);
    expect(demo.isSignedIn, isTrue);
    expect(demo.activeUser.name, 'Tanusree K');
    expect(demo.activeUser.department, Department.cce);
    expect(demo.activeUser.role, UserRole.student);
  });
}
