// lib/screens/people/person_detail.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../services/backend_service.dart';
import '../../widgets/profile/profile_sections.dart';
import '../chat/chat_screen.dart';

class PersonDetail extends StatefulWidget {
  final Person person;

  const PersonDetail({super.key, required this.person});

  @override
  State<PersonDetail> createState() => _PersonDetailState();
}

class _PersonDetailState extends State<PersonDetail> {
  bool _isConnected = false;

  @override
  Widget build(BuildContext context) {
    final peopleProvider = context.watch<PeopleProvider>();
    final currentUser = context.watch<DemoProvider>().activeUser;
    final livePerson = peopleProvider.findById(widget.person.id) ?? widget.person;
    final profileModel = livePerson.toUserModel();

    final isSelf = currentUser.id == livePerson.id;
    final canMessage = !isSelf &&
        BackendService.canMessage(currentUser.role, livePerson.role);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(livePerson.name),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfileHeaderCard(
              user: profileModel,
              isOwner: false,
              actionRow: isSelf
                  ? null
                  : Row(
                      children: [
                        if (canMessage) ...[
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
                              label: Text(
                                livePerson.role == UserRole.staff
                                    ? 'Message Staff'
                                    : 'Message Student',
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChatThreadScreen(peer: livePerson),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: Icon(
                              _isConnected ? Icons.check_circle_rounded : Icons.person_add_alt_1_outlined,
                              size: 17,
                            ),
                            label: Text(_isConnected ? 'Connected' : 'Connect'),
                            onPressed: () {
                              setState(() => _isConnected = !_isConnected);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    _isConnected
                                        ? 'Connected with ${livePerson.name}'
                                        : 'Disconnected from ${livePerson.name}',
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 16),
            ProfileDetailsBody(
              profile: profileModel,
              viewerId: currentUser.id,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
