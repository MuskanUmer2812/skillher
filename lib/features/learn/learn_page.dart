import 'package:flutter/material.dart';

import '../../core/theme/skillher_theme.dart';
import '../../widgets/skillher_scope.dart';
import '../create/create_listing_page.dart';
import 'teacher_profile_page.dart';

/// WF-05 Tutorials & Courses (Learn Tab) aligned with SkillHer SRS Page 12.
class LearnPage extends StatefulWidget {
  const LearnPage({super.key});

  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _selectedFilter = 'All'; // All | Video | PDF Guide | Beginner | Teachers
  bool _savedOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SkillHerScope.of(context);
    final allTutorials = state.activeTutorials;
    final filteredTutorials = allTutorials.where((t) {
      if (_savedOnly && !state.isTutorialBookmarked(t.tutorialId)) {
        return false;
      }
      if (_selectedFilter == 'Video' && t.resourceType != 'Video') {
        return false;
      }
      if (_selectedFilter == 'PDF Guide' && t.resourceType != 'PDF') {
        return false;
      }
      if (_selectedFilter == 'Beginner' && t.level != 'Beginner') {
        return false;
      }
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        return t.title.toLowerCase().contains(q) ||
            t.teacherName.toLowerCase().contains(q) ||
            t.categoryLabel.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final teachers = state.teachers.where((u) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return u.fullName.toLowerCase().contains(q) ||
          u.skills.any((s) => s.toLowerCase().contains(q));
    }).toList();

    const filters = <String>[
      'All',
      'Video',
      'PDF Guide',
      'Beginner',
      'Teachers',
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Learn Skills',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color(0xFF5B2D90),
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Row(
                  children: [
                    FilterChip(
                      selected: _savedOnly,
                      label: const Text('Saved ★'),
                      selectedColor: const Color(0xFFFCE7F3),
                      onSelected: (v) => setState(() => _savedOnly = v),
                    ),
                    if (state.currentUser.isTeacher || state.currentUser.isAdmin)
                      IconButton(
                        tooltip: 'Publish Tutorial',
                        icon: const Icon(
                          Icons.add_circle_outline,
                          color: SkillHerTheme.teal,
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const CreateListingPage(initialIsService: false),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: const InputDecoration(
                hintText: 'Search tutorials or topics...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final f = filters[index];
                  final active = _selectedFilter == f;
                  return ChoiceChip(
                    selected: active,
                    label: Text(f),
                    selectedColor: const Color(0xFF7C3AED),
                    labelStyle: TextStyle(
                      color: active ? Colors.white : const Color(0xFF5B2D90),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (_) => setState(() => _selectedFilter = f),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            if (_selectedFilter == 'Teachers') ...[
              const Text(
                'Verified Teachers & Mentors',
                style: TextStyle(
                  color: Color(0xFF5B2D90),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              ...teachers.map(
                (teacher) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TeacherProfilePage(teacher: teacher),
                        ),
                      );
                    },
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFFCE7F3),
                      child: Text(
                        teacher.initials,
                        style: const TextStyle(
                          color: Color(0xFF5B2D90),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    title: Row(
                      children: [
                        Text(
                          teacher.fullName,
                          style: const TextStyle(
                            color: Color(0xFF5B2D90),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (teacher.isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: SkillHerTheme.teal,
                          ),
                        ],
                      ],
                    ),
                    subtitle: Text(
                      '${teacher.city} • ${teacher.ratingAvg}★ • ${teacher.skills.join(", ")}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                ),
              ),
            ] else ...[
              if (filteredTutorials.isNotEmpty) ...[
                // Featured Video Tutorial card from WF-05 Page 12.
                InkWell(
                  onTap: () {
                    final first = filteredTutorials.first;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            'Playing "${first.title}" (${first.durationLabel})',
                          ),
                        ),
                      );
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFF1D4EA)),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x168B5CF6),
                          blurRadius: 14,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 118,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: <Color>[
                                Color(0xFFFCE7F3),
                                Color(0xFFF3E8FF),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const CircleAvatar(
                                radius: 22,
                                backgroundColor: Color(0xFF5B2D90),
                                child: Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Featured ${filteredTutorials.first.resourceType} • ${filteredTutorials.first.durationLabel}',
                                style: const TextStyle(
                                  color: Color(0xFF5B2D90),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          filteredTutorials.first.title,
                          style: const TextStyle(
                            color: Color(0xFF5B2D90),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'By ${filteredTutorials.first.teacherName} • ${filteredTutorials.first.level}',
                          style: const TextStyle(
                            color: Color(0xFF7A688A),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'More Tutorials',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFF5B2D90),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${filteredTutorials.length} found',
                    style: const TextStyle(
                      color: Color(0xFF7A688A),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (filteredTutorials.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No tutorials match your filter.',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ...filteredTutorials.map((tut) {
                  final saved = state.isTutorialBookmarked(tut.tutorialId);
                  final isPdf = tut.resourceType == 'PDF';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFF1D4EA)),
                    ),
                    child: ListTile(
                      onTap: () {
                        final teacher = state.teachers.firstWhere(
                          (u) => u.userId == tut.teacherId,
                          orElse: () => state.teachers.first,
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TeacherProfilePage(teacher: teacher),
                          ),
                        );
                      },
                      leading: CircleAvatar(
                        backgroundColor: isPdf
                            ? const Color(0xFFFCE7F3)
                            : const Color(0xFFF3E8FF),
                        child: Icon(
                          isPdf
                              ? Icons.picture_as_pdf_outlined
                              : Icons.play_arrow_rounded,
                          color: isPdf
                              ? const Color(0xFFDB2777)
                              : const Color(0xFF7C3AED),
                        ),
                      ),
                      title: Text(
                        tut.title,
                        style: const TextStyle(
                          color: Color(0xFF5B2D90),
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        '${tut.categoryLabel} • ${tut.durationLabel} • ${tut.teacherName}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: IconButton(
                        icon: Icon(
                          saved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: saved ? const Color(0xFFEC4899) : null,
                        ),
                        onPressed: () =>
                            state.toggleTutorialBookmark(tut.tutorialId),
                      ),
                    ),
                  );
                }),
            ],
          ],
        ),
      ),
    );
  }
}
