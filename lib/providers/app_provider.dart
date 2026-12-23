// lib/providers/app_provider.dart
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../data/mock_data.dart';
import '../services/backend_service.dart';

// ── Demo / Auth & Profile Provider ────────────────────────────────────────────
class DemoProvider extends ChangeNotifier {
  UserModel? _activeUser;
  bool _isDark = false;
  final List<UserModel> _users = List.from(demoUsers);
  PeopleProvider? _peopleProvider;

  UserModel get activeUser => _activeUser ?? demoUsers[0];
  bool get isSignedIn => _activeUser != null;
  bool get isDark => _isDark;
  List<UserModel> get users => List.unmodifiable(_users);

  void attachPeopleProvider(PeopleProvider peopleProvider) {
    _peopleProvider = peopleProvider;
  }

  void _syncUserEverywhere(UserModel updated) {
    final idx = _users.indexWhere((u) => u.id == updated.id);
    if (idx >= 0) {
      _users[idx] = updated;
    } else {
      _users.add(updated);
    }
    if (_activeUser?.id == updated.id) {
      _activeUser = updated;
    }
    _peopleProvider?.upsertFromUserModel(updated);
    BackendService.syncProfileUpdate(updated);
  }

  void signIn(UserModel user) {
    // Prefer latest persisted version from PeopleProvider if available
    final latestPerson = _peopleProvider?.findById(user.id);
    _activeUser = latestPerson != null ? latestPerson.toUserModel() : user;
    notifyListeners();
  }

  void logout() {
    _activeUser = null;
    notifyListeners();
  }

  bool loginWithCredentials({
    required String email,
    required String password,
    required UserRole role,
  }) {
    final cleanId = email.trim().toLowerCase();

    UserModel? found;
    try {
      found = _users.firstWhere(
        (u) =>
            (u.email.toLowerCase() == cleanId ||
                u.name.toLowerCase() == cleanId ||
                (u.studentId ?? '').toLowerCase() == cleanId ||
                (u.registrationNumber ?? '').toLowerCase() == cleanId) &&
            u.role == role,
      );
    } catch (_) {
      final pool = _peopleProvider?.allPeople ?? mockPeople;
      try {
        final p = pool.firstWhere(
          (p) =>
              ((p.email.isNotEmpty && p.email.toLowerCase() == cleanId) ||
                  p.name.toLowerCase() == cleanId ||
                  (p.studentId ?? '').toLowerCase() == cleanId ||
                  (p.registrationNumber ?? '').toLowerCase() == cleanId) &&
              p.role == role,
        );
        found = p.toUserModel();
      } catch (_) {
        // Unregistered students are NOT allowed to log in independently.
        if (role == UserRole.student) {
          throw const PolicyViolationException(
            'Student account not found in the authorized roster. Only pre-registered students can log in.',
            code: 'STUDENT_NOT_AUTHORIZED',
          );
        }
        final generatedName = cleanId.contains('@')
            ? cleanId
                .split('@')[0]
                .split('.')
                .map((s) =>
                    s.isEmpty ? '' : '${s[0].toUpperCase()}${s.substring(1)}')
                .join(' ')
            : cleanId;
        found = UserModel(
          id: 'u_${DateTime.now().millisecondsSinceEpoch}',
          name: generatedName.isNotEmpty ? generatedName : 'Sairam Staff',
          role: role,
          department: Department.cce,
          departmentLocked: true,
          title: role == UserRole.staff ? 'Assistant Professor' : 'Administrator',
          email: cleanId,
          bio: 'Authenticated Sairam LinkUp member.',
          areasOfExpertise: const ['Academics'],
        );
      }
    }

    _activeUser = found;
    notifyListeners();
    return true;
  }

  /// Required password update for first-time pre-registered student login & later changes.
  void changePassword({
    required String newPassword,
    required String confirmPassword,
  }) {
    final current = _activeUser;
    if (current == null) return;
    if (newPassword.trim().length < 8) {
      throw const PolicyViolationException(
        'New password must be at least 8 characters long.',
        code: 'WEAK_PASSWORD',
      );
    }
    if (newPassword != confirmPassword) {
      throw const PolicyViolationException(
        'Passwords do not match.',
        code: 'PASSWORD_MISMATCH',
      );
    }
    final updated = current.copyWith(mustChangePassword: false);
    _syncUserEverywhere(updated);
    notifyListeners();
  }

  UserModel signUp({
    required String name,
    required String email,
    required UserRole role,
    required Department department,
    String? year,
    String? title,
    String? batch,
  }) {
    if (role == UserRole.student) {
      throw const PolicyViolationException(
        'Student self-registration is disabled. Student accounts are pre-registered by the institution.',
        code: 'STUDENT_SIGNUP_DISABLED',
      );
    }

    final newUser = UserModel(
      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      role: role,
      department: department,
      departmentLocked: true,
      year: year,
      title: title,
      batch: batch,
      email: email.trim(),
      bio:
          'Registered ${role == UserRole.staff ? "Staff" : "Management"} member in ${department.shortName}.',
      areasOfExpertise: role == UserRole.staff
          ? const ['Teaching & Mentorship']
          : const [],
    );
    _users.add(newUser);
    _activeUser = newUser;
    _peopleProvider?.upsertFromUserModel(newUser);
    BackendService.syncSignup(newUser);
    notifyListeners();
    return newUser;
  }

  /// Updates mutable profile details while enforcing permanent department lock.
  void updateProfile({
    Department? attemptedDepartment,
    String? name,
    String? year,
    String? title,
    String? cgpa,
    String? bio,
    List<String>? skills,
    List<String>? extracurriculars,
    String? additionalInfo,
    List<String>? areasOfExpertise,
    List<String>? qualifications,
    String? avatarBase64,
    bool clearAvatar = false,
  }) {
    final current = _activeUser;
    if (current == null) return;

    if (attemptedDepartment != null) {
      BackendService.assertDepartmentImmutable(current, attemptedDepartment);
    }

    final updated = current.copyWith(
      name: name,
      year: year,
      title: title,
      cgpa: cgpa,
      bio: bio,
      skills: skills,
      extracurriculars: extracurriculars,
      additionalInfo: additionalInfo,
      areasOfExpertise: areasOfExpertise,
      qualifications: qualifications,
      avatarBase64: avatarBase64,
      clearAvatar: clearAvatar,
    );

    _syncUserEverywhere(updated);
    notifyListeners();
  }

  void addOrUpdateProject(ProjectItem item) {
    final current = _activeUser;
    if (current == null) return;
    final list = List<ProjectItem>.from(current.projectsAndInternships);
    final idx = list.indexWhere((p) => p.id == item.id);
    if (idx >= 0) {
      list[idx] = item;
    } else {
      list.insert(0, item);
    }
    _syncUserEverywhere(current.copyWith(projectsAndInternships: list));
    notifyListeners();
  }

  void deleteProject(String projectId) {
    final current = _activeUser;
    if (current == null) return;
    final list = current.projectsAndInternships
        .where((p) => p.id != projectId)
        .toList();
    _syncUserEverywhere(current.copyWith(projectsAndInternships: list));
    notifyListeners();
  }

  void addOrUpdateRecord({
    required String profileOwnerId,
    required ProfileRecord record,
  }) {
    final current = _activeUser;
    if (current == null) return;
    BackendService.assertRecordOwner(
      requesterId: current.id,
      profileOwnerId: profileOwnerId,
    );

    if (record.hasFile) {
      BackendService.validateDocumentUpload(
        requesterId: current.id,
        profileOwnerId: profileOwnerId,
        fileName: record.fileName!,
        mimeType: record.mimeType ?? 'application/octet-stream',
        sizeBytes: record.sizeBytes,
      );
    }

    final list = List<ProfileRecord>.from(current.records);
    final idx = list.indexWhere((r) => r.id == record.id);
    if (idx >= 0) {
      list[idx] = record;
    } else {
      list.insert(0, record);
    }
    _syncUserEverywhere(current.copyWith(records: list));
    notifyListeners();
  }

  void deleteRecord({
    required String profileOwnerId,
    required String recordId,
  }) {
    final current = _activeUser;
    if (current == null) return;
    BackendService.assertRecordOwner(
      requesterId: current.id,
      profileOwnerId: profileOwnerId,
    );
    final list = current.records.where((r) => r.id != recordId).toList();
    _syncUserEverywhere(current.copyWith(records: list));
    notifyListeners();
  }

  void toggleRecordPrivacy({
    required String profileOwnerId,
    required String recordId,
  }) {
    final current = _activeUser;
    if (current == null) return;
    BackendService.assertRecordOwner(
      requesterId: current.id,
      profileOwnerId: profileOwnerId,
    );
    final list = current.records
        .map((r) => r.id == recordId ? r.copyWith(isPublic: !r.isPublic) : r)
        .toList();
    _syncUserEverywhere(current.copyWith(records: list));
    notifyListeners();
  }

  void switchUser(int index) {
    if (index < _users.length) {
      _activeUser = _users[index];
      notifyListeners();
    }
  }

  void switchRole(UserRole role) {
    final matching = _users.where((u) => u.role == role).toList();
    if (matching.isNotEmpty) {
      _activeUser = matching.first;
      notifyListeners();
    }
  }

  void toggleTheme() {
    _isDark = !_isDark;
    notifyListeners();
  }
}

// ── Chat / Messaging Provider (Strict Student <-> Staff Rules) ───────────────
class ChatProvider extends ChangeNotifier {
  final List<ChatMessage> _messages = List.from(mockChatMessages);

  List<ChatMessage> get allMessages => List.unmodifiable(_messages);

  /// Returns only contacts that the [currentUser] is allowed to message.
  /// Students can ONLY message Staff. Staff can message Students.
  /// Students NEVER see other Students in messaging contacts.
  List<Person> allowedContacts(UserModel currentUser, List<Person> directory) {
    return directory.where((p) {
      if (p.id == currentUser.id) return false;
      return BackendService.canMessage(currentUser.role, p.role);
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  List<ChatMessage> conversation(String userId, String peerId) {
    return _messages
        .where((m) =>
            (m.senderId == userId && m.recipientId == peerId) ||
            (m.senderId == peerId && m.recipientId == userId))
        .toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
  }

  ChatMessage? lastMessageWith(String userId, String peerId) {
    final conv = conversation(userId, peerId);
    return conv.isEmpty ? null : conv.last;
  }

  void sendMessage({
    required UserModel sender,
    required UserModel recipient,
    required String text,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    BackendService.assertCanMessage(sender, recipient);

    final msg = ChatMessage(
      id: 'cm_${DateTime.now().millisecondsSinceEpoch}',
      senderId: sender.id,
      recipientId: recipient.id,
      text: trimmed,
      sentAt: DateTime.now(),
    );
    _messages.add(msg);
    BackendService.syncSendMessage(msg, sender, recipient);
    notifyListeners();
  }
}

// ── Announcement Provider ─────────────────────────────────────────────────────
class AnnouncementProvider extends ChangeNotifier {
  final List<Announcement> _items = List.from(mockAnnouncements);
  final Set<String> _bookmarked = {};
  AnnouncementCategory? _filterCategory;
  String _searchQuery = '';

  List<Announcement> get items => _filtered;
  Set<String> get bookmarked => _bookmarked;
  AnnouncementCategory? get filterCategory => _filterCategory;
  String get searchQuery => _searchQuery;

  List<Announcement> get _filtered {
    return _items.where((a) {
      final matchCat = _filterCategory == null || a.category == _filterCategory;
      final q = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          a.title.toLowerCase().contains(q) ||
          a.summary.toLowerCase().contains(q) ||
          a.authorName.toLowerCase().contains(q);
      return matchCat && matchSearch;
    }).toList()
      ..sort((a, b) {
        if (a.isPinned && !b.isPinned) return -1;
        if (!a.isPinned && b.isPinned) return 1;
        return b.postedAt.compareTo(a.postedAt);
      });
  }

  List<Announcement> forDept(Department dept) =>
      _items.where((a) => a.isCollegeWide || a.targetDept == dept).toList()
        ..sort((a, b) => b.postedAt.compareTo(a.postedAt));

  bool isBookmarked(String id) => _bookmarked.contains(id);

  void toggleBookmark(String id) {
    if (_bookmarked.contains(id)) {
      _bookmarked.remove(id);
    } else {
      _bookmarked.add(id);
    }
    notifyListeners();
  }

  void setFilter(AnnouncementCategory? cat) {
    _filterCategory = cat;
    notifyListeners();
  }

  void setSearch(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void addAnnouncement(Announcement a) {
    _items.insert(0, a);
    notifyListeners();
  }
}

// ── Event Provider ────────────────────────────────────────────────────────────
class EventProvider extends ChangeNotifier {
  final List<Event> _items = List.from(mockEvents);
  final Set<String> _rsvpd = {};
  EventCategory? _filterCategory;
  String _searchQuery = '';

  List<Event> get items => _filtered;
  Set<String> get rsvpd => _rsvpd;
  EventCategory? get filterCategory => _filterCategory;

  List<Event> get _filtered {
    return _items.where((e) {
      final matchCat = _filterCategory == null || e.category == _filterCategory;
      final q = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.description.toLowerCase().contains(q) ||
          e.host.toLowerCase().contains(q);
      return matchCat && matchSearch;
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  List<Event> forDept(Department dept) =>
      _items.where((e) => e.isCollegeWide || e.targetDept == dept).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  bool isRsvpd(String id) => _rsvpd.contains(id);

  void toggleRsvp(String id) {
    if (_rsvpd.contains(id)) {
      _rsvpd.remove(id);
    } else {
      _rsvpd.add(id);
    }
    notifyListeners();
  }

  void setFilter(EventCategory? cat) {
    _filterCategory = cat;
    notifyListeners();
  }

  void setSearch(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void addEvent(Event e) {
    _items.insert(0, e);
    notifyListeners();
  }
}

// ── Opportunity Provider ──────────────────────────────────────────────────────
class OpportunityProvider extends ChangeNotifier {
  final List<Opportunity> _items = List.from(mockOpportunities);
  final Set<String> _saved = {};
  final Set<String> _interested = {};
  OpportunityType? _filterType;
  String _searchQuery = '';

  List<Opportunity> get items => _filtered;
  Set<String> get saved => _saved;
  OpportunityType? get filterType => _filterType;

  List<Opportunity> get _filtered {
    return _items.where((o) {
      final matchType = _filterType == null || o.type == _filterType;
      final q = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          o.company.toLowerCase().contains(q) ||
          o.role.toLowerCase().contains(q) ||
          o.description.toLowerCase().contains(q);
      return matchType && matchSearch;
    }).toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
  }

  bool isSaved(String id) => _saved.contains(id);
  bool isInterested(String id) => _interested.contains(id);

  void toggleSave(String id) {
    if (_saved.contains(id)) {
      _saved.remove(id);
    } else {
      _saved.add(id);
    }
    notifyListeners();
  }

  void toggleInterest(String id) {
    if (_interested.contains(id)) {
      _interested.remove(id);
    } else {
      _interested.add(id);
    }
    notifyListeners();
  }

  void setFilter(OpportunityType? type) {
    _filterType = type;
    notifyListeners();
  }

  void setSearch(String q) {
    _searchQuery = q;
    notifyListeners();
  }
}

// ── People Provider ───────────────────────────────────────────────────────────
class PeopleProvider extends ChangeNotifier {
  final List<Person> _all = List.from(mockPeople);
  UserRole? _filterRole;
  Department? _filterDept;
  String _searchQuery = '';

  List<Person> get allPeople => List.unmodifiable(_all);
  List<Person> get items => _filtered;
  UserRole? get filterRole => _filterRole;
  Department? get filterDept => _filterDept;
  String get searchQuery => _searchQuery;

  Person? findById(String id) {
    try {
      return _all.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Person? findByName(String name) {
    try {
      return _all.firstWhere(
        (p) => p.name.toLowerCase() == name.trim().toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  void upsertFromUserModel(UserModel user) {
    final person = user.toPerson();
    final idx = _all.indexWhere((p) => p.id == user.id);
    if (idx >= 0) {
      _all[idx] = person;
    } else {
      _all.add(person);
    }
    notifyListeners();
  }

  List<Person> get _filtered {
    return _all.where((p) {
      final matchRole = _filterRole == null || p.role == _filterRole;
      final matchDept = _filterDept == null || p.department == _filterDept;
      final q = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.department.displayName.toLowerCase().contains(q) ||
          p.skills.any((s) => s.toLowerCase().contains(q)) ||
          p.areasOfExpertise.any((s) => s.toLowerCase().contains(q)) ||
          (p.batch ?? '').toLowerCase().contains(q);
      return matchRole && matchDept && matchSearch;
    }).toList();
  }

  List<Person> forDept(Department dept) =>
      _all.where((p) => p.department == dept).toList();

  List<Person> forDeptAndYear(Department dept, String? year) => _all
      .where((p) =>
          p.department == dept &&
          p.role == UserRole.student &&
          (year == null || p.year == year))
      .toList()
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  void setRoleFilter(UserRole? role) {
    _filterRole = role;
    notifyListeners();
  }

  void setDeptFilter(Department? dept) {
    _filterDept = dept;
    notifyListeners();
  }

  void setSearch(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void clearFilters() {
    _filterRole = null;
    _filterDept = null;
    _searchQuery = '';
    notifyListeners();
  }
}
