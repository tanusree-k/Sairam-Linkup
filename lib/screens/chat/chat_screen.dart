// lib/screens/chat/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../app/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../services/backend_service.dart';
import '../../widgets/common/avatar_widget.dart';
import '../../widgets/common/clay_card.dart';
import '../people/person_detail.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _search = '';
  String? _selectedPeerId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demo = context.watch<DemoProvider>();
    final peopleProvider = context.watch<PeopleProvider>();
    final chatProvider = context.watch<ChatProvider>();
    final currentUser = demo.activeUser;

    final contacts = chatProvider
        .allowedContacts(currentUser, peopleProvider.allPeople)
        .where((p) {
          if (_search.isEmpty) return true;
          final q = _search.toLowerCase();
          return p.name.toLowerCase().contains(q) ||
              p.department.shortName.toLowerCase().contains(q) ||
              (p.title ?? '').toLowerCase().contains(q);
        })
        .toList();

    final isWide = MediaQuery.of(context).size.width >= 760;

    Person? selectedPeer;
    if (_selectedPeerId != null) {
      try {
        selectedPeer = contacts.firstWhere((c) => c.id == _selectedPeerId);
      } catch (_) {
        selectedPeer = contacts.isNotEmpty ? contacts.first : null;
      }
    } else if (isWide && contacts.isNotEmpty) {
      selectedPeer = contacts.first;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Messages'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: currentUser.role == UserRole.management
          ? _buildManagementRestrictionNotice()
          : isWide
              ? Row(
                  children: [
                    SizedBox(
                      width: 320,
                      child: _buildContactPane(currentUser, contacts, selectedPeer, chatProvider, true),
                    ),
                    const VerticalDivider(width: 1, color: AppColors.border),
                    Expanded(
                      child: selectedPeer != null
                          ? _ChatConversationPane(
                              currentUser: currentUser,
                              peer: selectedPeer,
                            )
                          : _buildNoContactPlaceholder(currentUser),
                    ),
                  ],
                )
              : _buildContactPane(currentUser, contacts, null, chatProvider, false),
    );
  }

  Widget _buildManagementRestrictionNotice() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ClayCard(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.clayBlue,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.forum_outlined, size: 32, color: AppColors.primaryDark),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Student ↔ Staff Messaging',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Direct chat in Sairam LinkUp is dedicated exclusively to Student and Staff academic communication.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary, height: 1.45),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContactPane(
    UserModel currentUser,
    List<Person> contacts,
    Person? selectedPeer,
    ChatProvider chatProvider,
    bool isWide,
  ) {
    final allowedRoleLabel = currentUser.role == UserRole.student ? 'Staff Members' : 'Students';

    return Container(
      color: AppColors.surface,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.clayBlue,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_user_outlined, size: 15, color: AppColors.primaryDark),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          currentUser.role == UserRole.student
                              ? 'Showing Staff contacts only (Student-to-Student chat is disabled)'
                              : 'Showing Student contacts for Staff communication',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'Search $allowedRoleLabel...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 19, color: AppColors.textMuted),
                    isDense: true,
                    suffixIcon: _search.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 17),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _search = '');
                            },
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: contacts.isEmpty
                ? Center(
                    child: Text(
                      'No $allowedRoleLabel found',
                      style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                    ),
                  )
                : ListView.separated(
                    itemCount: contacts.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.divider),
                    itemBuilder: (ctx, i) {
                      final peer = contacts[i];
                      final lastMsg = chatProvider.lastMessageWith(currentUser.id, peer.id);
                      final isSelected = selectedPeer?.id == peer.id;

                      return ListTile(
                        selected: isSelected,
                        selectedTileColor: AppColors.clayBlue,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        leading: AvatarWidget(
                          name: peer.name,
                          avatarBase64: peer.avatarBase64,
                          role: peer.role,
                          size: 42,
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                peer.name,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (lastMsg != null)
                              Text(
                                DateFormat('HH:mm').format(lastMsg.sentAt),
                                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                              ),
                          ],
                        ),
                        subtitle: Text(
                          lastMsg?.text ?? peer.subtitle,
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () {
                          if (isWide) {
                            setState(() => _selectedPeerId = peer.id);
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChatThreadScreen(peer: peer),
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoContactPlaceholder(UserModel currentUser) {
    return const Center(
      child: Text(
        'Select a conversation to start messaging.',
        style: TextStyle(fontSize: 14, color: AppColors.textMuted),
      ),
    );
  }
}

/// Standalone thread screen used on mobile or when clicking "Message" from a profile.
class ChatThreadScreen extends StatelessWidget {
  final Person peer;

  const ChatThreadScreen({super.key, required this.peer});

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<DemoProvider>().activeUser;
    final allowed = BackendService.canMessage(currentUser.role, peer.role);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        titleSpacing: 0,
        title: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PersonDetail(person: peer)),
          ),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
            child: Row(
              children: [
                AvatarWidget(
                  name: peer.name,
                  avatarBase64: peer.avatarBase64,
                  role: peer.role,
                  size: 36,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        peer.name,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${peer.roleLabel} · ${peer.department.shortName} · View Profile',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: allowed
          ? _ChatConversationPane(currentUser: currentUser, peer: peer)
          : const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Direct messaging is restricted to Student ↔ Staff conversations.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),
    );
  }
}

class _ChatConversationPane extends StatefulWidget {
  final UserModel currentUser;
  final Person peer;

  const _ChatConversationPane({
    required this.currentUser,
    required this.peer,
  });

  @override
  State<_ChatConversationPane> createState() => _ChatConversationPaneState();
}

class _ChatConversationPaneState extends State<_ChatConversationPane> {
  final TextEditingController _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  void _send() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;

    try {
      context.read<ChatProvider>().sendMessage(
        sender: widget.currentUser,
        recipient: widget.peer.toUserModel(),
        text: text,
      );
      _msgCtrl.clear();
    } on PolicyViolationException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = context
        .watch<ChatProvider>()
        .conversation(widget.currentUser.id, widget.peer.id);

    return Column(
      children: [
        // Peer Banner (Clickable -> Profile)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              AvatarWidget(
                name: widget.peer.name,
                avatarBase64: widget.peer.avatarBase64,
                role: widget.peer.role,
                size: 36,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.peer.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      widget.peer.subtitle,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PersonDetail(person: widget.peer),
                    ),
                  );
                },
                icon: const Icon(Icons.person_outline_rounded, size: 16),
                label: const Text('View Profile', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),

        // Messages List
        Expanded(
          child: messages.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.clayBlue,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.chat_bubble_outline_rounded, size: 28, color: AppColors.primaryDark),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Start a conversation with ${widget.peer.name}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Messages are limited to Student ↔ Staff communication.',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (ctx, i) {
                    final m = messages[i];
                    final isMe = m.senderId == widget.currentUser.id;
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 440),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isMe ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(14),
                            topRight: const Radius.circular(14),
                            bottomLeft: Radius.circular(isMe ? 14 : 4),
                            bottomRight: Radius.circular(isMe ? 4 : 14),
                          ),
                          border: isMe ? null : Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.text,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: isMe ? Colors.white : AppColors.textPrimary,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('MMM d · HH:mm').format(m.sentAt),
                              style: TextStyle(
                                fontSize: 10.5,
                                color: isMe
                                    ? Colors.white.withValues(alpha: 0.78)
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),

        // Input Bar
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _msgCtrl,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: 'Message ${widget.peer.name}...',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: _send,
                icon: const Icon(Icons.send_rounded, size: 17),
                label: const Text('Send'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
