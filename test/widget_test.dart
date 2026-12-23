// test/widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sairam_linkup/data/mock_data.dart';
import 'package:sairam_linkup/main.dart';
import 'package:sairam_linkup/models/models.dart';
import 'package:sairam_linkup/providers/app_provider.dart';
import 'package:sairam_linkup/screens/department/department_screen.dart';
import 'package:sairam_linkup/services/backend_service.dart';

void main() {
  testWidgets('Sairam LinkUp smoke test', (WidgetTester tester) async {
    final people = PeopleProvider();
    final demo = DemoProvider()..attachPeopleProvider(people);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: people),
          ChangeNotifierProvider.value(value: demo),
          ChangeNotifierProvider(create: (_) => ChatProvider()),
          ChangeNotifierProvider(create: (_) => AnnouncementProvider()),
          ChangeNotifierProvider(create: (_) => EventProvider()),
          ChangeNotifierProvider(create: (_) => OpportunityProvider()),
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

  test('Login as Tanusree K selects CCE student account with enhanced fields', () {
    final people = PeopleProvider();
    final demo = DemoProvider()..attachPeopleProvider(people);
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
    expect(demo.activeUser.cgpa, isNotEmpty);
    expect(demo.activeUser.projectsAndInternships, isNotEmpty);
    expect(demo.activeUser.extracurriculars, isNotEmpty);
    expect(demo.activeUser.records, isNotEmpty);
  });

  test('Department is permanent after signup and rejects modification', () {
    final people = PeopleProvider();
    final demo = DemoProvider()..attachPeopleProvider(people);

    final user = demo.signUp(
      name: 'New CCE Student',
      email: 'new.student@sairam.edu.in',
      role: UserRole.student,
      department: Department.cce,
      year: '2',
    );

    expect(user.department, Department.cce);
    expect(user.departmentLocked, isTrue);

    expect(
      () => demo.updateProfile(
        attemptedDepartment: Department.cse,
        bio: 'Trying to switch dept',
      ),
      throwsA(isA<PolicyViolationException>()),
    );
    expect(demo.activeUser.department, Department.cce);
  });

  test('Document upload, owner-only editing, and privacy filtering are enforced', () {
    final people = PeopleProvider();
    final demo = DemoProvider()..attachPeopleProvider(people);
    demo.signIn(demoUsers.first);
    final ownerId = demo.activeUser.id;

    final privateDoc = ProfileRecord(
      id: 'rec_priv_1',
      title: 'Private Transcript',
      category: AchievementCategory.document,
      fileName: 'transcript.pdf',
      mimeType: 'application/pdf',
      sizeBytes: 12000,
      isPublic: false,
      createdAt: DateTime.now(),
    );

    demo.addOrUpdateRecord(profileOwnerId: ownerId, record: privateDoc);
    expect(
      BackendService.filterVisibleRecords(
        records: demo.activeUser.records,
        viewerId: ownerId,
        profileOwnerId: ownerId,
      ).any((r) => r.id == 'rec_priv_1'),
      isTrue,
    );
    expect(
      BackendService.filterVisibleRecords(
        records: demo.activeUser.records,
        viewerId: 'other_user',
        profileOwnerId: ownerId,
      ).any((r) => r.id == 'rec_priv_1'),
      isFalse,
    );

    // Non-owner cannot add or delete records
    expect(
      () => demo.addOrUpdateRecord(profileOwnerId: 'f1', record: privateDoc),
      throwsA(isA<PolicyViolationException>()),
    );

    // Unsupported file type is rejected
    final badDoc = privateDoc.copyWith(
      fileName: 'malware.exe',
      mimeType: 'application/x-msdownload',
    );
    expect(
      () => demo.addOrUpdateRecord(profileOwnerId: ownerId, record: badDoc),
      throwsA(isA<PolicyViolationException>()),
    );

    demo.deleteRecord(profileOwnerId: ownerId, recordId: 'rec_priv_1');
    expect(demo.activeUser.records.any((r) => r.id == 'rec_priv_1'), isFalse);
  });

  test('Chat strictly allows Student <-> Staff and blocks Student <-> Student', () {
    final chat = ChatProvider();
    final student1 = mockPeople.firstWhere((p) => p.id == 'p19').toUserModel(); // Tanusree K
    final student2 = mockPeople.firstWhere((p) => p.id == 'p1').toUserModel();  // Aarthi B
    final staff = mockPeople.firstWhere((p) => p.id == 'f1').toUserModel();     // Dr. Pachhaiammal Priya

    // Student contact list contains zero students
    final studentContacts = chat.allowedContacts(student1, mockPeople);
    expect(studentContacts, isNotEmpty);
    expect(studentContacts.every((p) => p.role == UserRole.staff), isTrue);

    // Staff contact list contains students
    final staffContacts = chat.allowedContacts(staff, mockPeople);
    expect(staffContacts, isNotEmpty);
    expect(staffContacts.every((p) => p.role == UserRole.student), isTrue);

    // Student -> Student throws PolicyViolationException
    expect(
      () => chat.sendMessage(
        sender: student1,
        recipient: student2,
        text: 'Hi fellow student',
      ),
      throwsA(isA<PolicyViolationException>()),
    );

    // Student -> Staff and Staff -> Student succeed
    chat.sendMessage(
      sender: student1,
      recipient: staff,
      text: 'Hello Ma’am, quick question about the lab.',
    );
    chat.sendMessage(
      sender: staff,
      recipient: student1,
      text: 'Sure Tanusree, go ahead.',
    );

    final conv = chat.conversation(student1.id, staff.id);
    expect(conv.any((m) => m.text.contains('quick question')), isTrue);
    expect(conv.any((m) => m.text.contains('Sure Tanusree')), isTrue);
  });

  testWidgets('Department Portal has no switcher dropdown and restricts access to own department students & staff', (WidgetTester tester) async {
    final cceStudent = mockPeople.firstWhere((p) => p.id == 'p19').toUserModel();
    final cceStaff = mockPeople.firstWhere((p) => p.id == 'f1').toUserModel();
    const cseStudent = UserModel(
      id: 'u_cse',
      name: 'CSE Student',
      role: UserRole.student,
      department: Department.cse,
      email: 'cse@sairam.edu.in',
    );
    const mgmtUser = UserModel(
      id: 'u_mgmt',
      name: 'Dean',
      role: UserRole.management,
      department: Department.cce,
      email: 'dean@sairam.edu.in',
    );

    expect(BackendService.canAccessDepartment(cceStudent, Department.cce), isTrue);
    expect(BackendService.canAccessDepartment(cceStaff, Department.cce), isTrue);
    expect(BackendService.canAccessDepartment(cseStudent, Department.cce), isFalse);
    expect(BackendService.canAccessDepartment(mgmtUser, Department.cce), isFalse);
    expect(
      () => BackendService.assertCanAccessDepartment(cseStudent, Department.cce),
      throwsA(isA<PolicyViolationException>()),
    );

    final people = PeopleProvider();
    final demo = DemoProvider()
      ..attachPeopleProvider(people)
      ..signIn(cceStudent);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: people),
          ChangeNotifierProvider.value(value: demo),
          ChangeNotifierProvider(create: (_) => AnnouncementProvider()),
          ChangeNotifierProvider(create: (_) => EventProvider()),
        ],
        child: const MaterialApp(home: DepartmentScreen()),
      ),
    );

    expect(find.text('Department Portal'), findsOneWidget);
    expect(find.byType(DropdownButton<Department>), findsNothing);
    expect(find.text('Computer and Communication Engineering'), findsOneWidget);
  });
}
