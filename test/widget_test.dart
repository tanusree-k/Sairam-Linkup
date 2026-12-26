// test/widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sairam_linkup/data/mock_data.dart';
import 'package:sairam_linkup/main.dart';
import 'package:sairam_linkup/models/models.dart';
import 'package:sairam_linkup/providers/app_provider.dart';
import 'package:sairam_linkup/screens/department/department_screen.dart';
import 'package:sairam_linkup/screens/events/event_detail.dart';
import 'package:sairam_linkup/widgets/cards/event_card.dart';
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

  test('CCE Final-Year roster contains all 59 actual students organized under Year 4', () {
    final people = PeopleProvider();
    final cceYear4 = people.forDeptAndYear(Department.cce, '4');
    final cceYear3 = people.forDeptAndYear(Department.cce, '3');

    expect(cceYear4.length, 59);
    expect(cceYear3, isEmpty);

    // Verify exact records from PDF
    final tanusree = cceYear4.firstWhere((p) => p.studentId == 'SIT23CO005');
    expect(tanusree.name, 'TANUSREE K');
    expect(tanusree.registrationNumber, '412413422059');
    expect(tanusree.batch, '2023-2027');

    final first = cceYear4.firstWhere((p) => p.studentId == 'SIT23CO015');
    expect(first.name, 'AARTHI B');
    expect(first.registrationNumber, '412413422001');

    final last = cceYear4.firstWhere((p) => p.studentId == 'SIT23CO060');
    expect(last.name, 'YUVANKRISHNAN K G');
    expect(last.registrationNumber, '412413421061');

    // Verify official institutional email format (<lowercase_student_id>@sairamtap.edu.in)
    expect(
      cceYear4.every((p) => p.email == '${p.studentId!.toLowerCase()}@sairamtap.edu.in'),
      isTrue,
    );
    expect(tanusree.email, 'sit23co005@sairamtap.edu.in');

    final cceFaculty = mockPeople
        .where((p) => p.department == Department.cce && p.role == UserRole.staff)
        .toList();
    expect(cceFaculty.length, 8);
    expect(cceFaculty.first.name, 'Dr. Pachhaiammal Priya');
    expect(cceFaculty.first.title, contains('HOD'));
  });

  test('Student signup is disabled, unauthorized students are blocked, and first login requires password change', () {
    final people = PeopleProvider();
    final demo = DemoProvider()..attachPeopleProvider(people);

    // Independent student signup is strictly blocked
    expect(
      () => demo.signUp(
        name: 'Random Student',
        email: 'random@sairam.edu.in',
        role: UserRole.student,
        department: Department.cce,
        year: '4',
      ),
      throwsA(isA<PolicyViolationException>()),
    );

    // Unregistered student login is blocked
    expect(
      () => demo.loginWithCredentials(
        email: 'unregistered.student@sairam.edu.in',
        password: 'wrong',
        role: UserRole.student,
      ),
      throwsA(isA<PolicyViolationException>()),
    );

    // Pre-registered student logs in with institutional email and must change password
    final ok = demo.loginWithCredentials(
      email: 'sit23co005@sairamtap.edu.in',
      password: 'temp',
      role: UserRole.student,
    );
    expect(ok, isTrue);
    expect(demo.activeUser.name, 'TANUSREE K');
    expect(demo.activeUser.mustChangePassword, isTrue);

    // Weak password rejected
    expect(
      () => demo.changePassword(newPassword: 'short', confirmPassword: 'short'),
      throwsA(isA<PolicyViolationException>()),
    );

    // Valid password clears mustChangePassword flag
    demo.changePassword(newPassword: 'StrongPassword123', confirmPassword: 'StrongPassword123');
    expect(demo.activeUser.mustChangePassword, isFalse);
  });

  test('Staff registration works and department is permanent after signup', () {
    final people = PeopleProvider();
    final demo = DemoProvider()..attachPeopleProvider(people);

    final staff = demo.signUp(
      name: 'New Staff Member',
      email: 'new.staff@sairam.edu.in',
      role: UserRole.staff,
      department: Department.cce,
      title: 'Assistant Professor',
    );

    expect(staff.department, Department.cce);
    expect(staff.departmentLocked, isTrue);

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

    expect(
      () => demo.addOrUpdateRecord(profileOwnerId: 'f1', record: privateDoc),
      throwsA(isA<PolicyViolationException>()),
    );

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
    final student1 = mockPeople.firstWhere((p) => p.studentId == 'SIT23CO005').toUserModel();
    final student2 = mockPeople.firstWhere((p) => p.studentId == 'SIT23CO015').toUserModel();
    final staff = mockPeople.firstWhere((p) => p.id == 'f1').toUserModel();

    final studentContacts = chat.allowedContacts(student1, mockPeople);
    expect(studentContacts, isNotEmpty);
    expect(studentContacts.every((p) => p.role == UserRole.staff), isTrue);

    final staffContacts = chat.allowedContacts(staff, mockPeople);
    expect(staffContacts, isNotEmpty);
    expect(staffContacts.every((p) => p.role == UserRole.student), isTrue);

    expect(
      () => chat.sendMessage(
        sender: student1,
        recipient: student2,
        text: 'Hi fellow student',
      ),
      throwsA(isA<PolicyViolationException>()),
    );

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
    final cceStudent = mockPeople.firstWhere((p) => p.studentId == 'SIT23CO005').toUserModel();
    final cceStaff = mockPeople.firstWhere((p) => p.id == 'f1').toUserModel();
    const cseStudent = UserModel(
      id: 'u_cse',
      name: 'CSE Student',
      role: UserRole.student,
      department: Department.cse,
      email: '',
    );

    expect(BackendService.canAccessDepartment(cceStudent, Department.cce), isTrue);
    expect(BackendService.canAccessDepartment(cceStaff, Department.cce), isTrue);
    expect(BackendService.canAccessDepartment(cseStudent, Department.cce), isFalse);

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

  testWidgets('Student login shows Apply button instead of RSVP in events, and careers have internship apply links', (WidgetTester tester) async {
    final cceStudent = mockPeople.firstWhere((p) => p.studentId == 'SIT23CO005').toUserModel();
    final people = PeopleProvider();
    final demo = DemoProvider()
      ..attachPeopleProvider(people)
      ..signIn(cceStudent);
    final events = EventProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: people),
          ChangeNotifierProvider.value(value: demo),
          ChangeNotifierProvider.value(value: events),
        ],
        child: MaterialApp(home: Scaffold(body: EventCard(event: mockEvents.first))),
      ),
    );

    expect(find.text('Apply'), findsOneWidget);
    expect(find.text('RSVP'), findsNothing);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: people),
          ChangeNotifierProvider.value(value: demo),
          ChangeNotifierProvider.value(value: events),
        ],
        child: MaterialApp(home: EventDetail(event: mockEvents.first)),
      ),
    );

    expect(find.text('Apply for this Event'), findsOneWidget);
    expect(find.textContaining('RSVP'), findsNothing);

    final internships = mockOpportunities.where((o) => o.type == OpportunityType.internship).toList();
    expect(internships.length, greaterThanOrEqualTo(5));
    expect(
      mockOpportunities.every((o) => o.applyUrl != null && o.applyUrl!.startsWith('https://')),
      isTrue,
    );
  });
}
