import 'package:flutter/material.dart';

import '../../core/models/skillher_models.dart';
import '../../core/theme/skillher_theme.dart';
import '../../widgets/skillher_scope.dart';
import '../chat/chat_screen.dart';

/// WF-06 Teacher / Tutor Profile aligned with SkillHer SRS Page 12.
class TeacherProfilePage extends StatelessWidget {
  const TeacherProfilePage({
    super.key,
    required this.teacher,
  });

  final SkillHerUser teacher;

  @override
  Widget build(BuildContext context) {
    final state = SkillHerScope.of(context);
    final isSaved = state.isTeacherSaved(teacher.userId);
    final tutorials = state.tutorialsForTeacher(teacher.userId);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Teacher / Tutor',
          style: TextStyle(
            color: SkillHerTheme.navy,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 42,
              backgroundColor: const Color(0xFFF3E8FF),
              child: Text(
                teacher.initials,
                style: const TextStyle(
                  color: Color(0xFF5B2D90),
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                teacher.fullName,
                style: const TextStyle(
                  color: SkillHerTheme.navy,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (teacher.isVerified) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.verified_rounded,
                  color: SkillHerTheme.teal,
                  size: 18,
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Skill Mentor • ${teacher.city}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: SkillHerTheme.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  value: '${tutorials.length}',
                  label: 'Tutorials',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  value: teacher.ratingCount > 0
                      ? '${teacher.ratingAvg}★'
                      : '${teacher.ratingCount}',
                  label: teacher.ratingCount > 0 ? 'Rating' : 'Reviews',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  value: '${teacher.learnersCount}',
                  label: 'Learners',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    final thread = state.openOrCreateConversation(
                      peerId: teacher.userId,
                      peerName: teacher.fullName,
                      contextType: 'tutorial',
                      contextId:
                          tutorials.isNotEmpty ? tutorials.first.tutorialId : '',
                      contextTitle: 'Mentorship Q&A with ${teacher.firstName}',
                      contextStatus: 'Mentor',
                    );
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ChatScreen(conversationId: thread.conversationId),
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: SkillHerTheme.teal,
                    minimumSize: const Size(0, 46),
                  ),
                  child: const Text('Message Teacher'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    state.toggleSaveTeacher(teacher.userId);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            isSaved
                                ? 'Removed ${teacher.firstName} from saved tutors.'
                                : 'Saved ${teacher.firstName} to your tutors.',
                          ),
                        ),
                      );
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 46),
                  ),
                  child: Text(isSaved ? 'Saved Tutor ✓' : 'Save Tutor'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'About Mentor',
            style: TextStyle(
              color: SkillHerTheme.navy,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            teacher.bio,
            style: const TextStyle(
              color: SkillHerTheme.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: teacher.skills
                .map(
                  (skill) => Chip(
                    label: Text(skill),
                    backgroundColor: const Color(0xFFF3E8FF),
                    labelStyle: const TextStyle(
                      color: Color(0xFF5B2D90),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          const Text(
            'Published Tutorials',
            style: TextStyle(
              color: SkillHerTheme.navy,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          if (tutorials.isEmpty)
            const Text(
              'No published tutorials yet.',
              style: TextStyle(color: SkillHerTheme.textSecondary),
            )
          else
            ...tutorials.map(
              (tut) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFFCE7F3),
                    child: Icon(
                      tut.resourceType == 'PDF'
                          ? Icons.picture_as_pdf_outlined
                          : Icons.play_arrow_rounded,
                      color: const Color(0xFFDB2777),
                    ),
                  ),
                  title: Text(
                    tut.title,
                    style: const TextStyle(
                      color: SkillHerTheme.navy,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text('${tut.resourceType} • ${tut.durationLabel}'),
                  trailing: IconButton(
                    icon: Icon(
                      state.isTutorialBookmarked(tut.tutorialId)
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: SkillHerTheme.rose,
                    ),
                    onPressed: () => state.toggleTutorialBookmark(tut.tutorialId),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SkillHerTheme.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: SkillHerTheme.navy,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: SkillHerTheme.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
