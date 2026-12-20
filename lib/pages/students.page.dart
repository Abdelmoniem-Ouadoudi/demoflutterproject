import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/student.service.dart';
import '../theme.dart';
import 'student_edit.page.dart';

class StudentsPage extends StatefulWidget {
  const StudentsPage({super.key});

  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  final _service = StudentService();
  List<Student> _students = [];
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    var students = <Student>[];
    var error = '';
    try {
      students = await _service.getAll();
    } catch (e) {
      error = 'Cannot load the students: $e';
    }
    if (!mounted) return; // the page was closed while waiting
    setState(() {
      _students = students;
      _error = error;
      _loading = false;
    });
  }

  Future<void> _delete(Student s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete student?'),
        content: Text('${s.firstName} ${s.lastName} will be deleted.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Delete',
                  style: TextStyle(color: Theme.of(context).colorScheme.error))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final errorColor = Theme.of(context).colorScheme.error;
    try {
      await _service.delete(s.id!);
      messenger.showSnackBar(const SnackBar(content: Text('Student deleted')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(
          content: Text('Delete failed: $e'),
          backgroundColor: errorColor));
    }
    _load();
  }

  // s == null opens an empty form to create a student.
  Future<void> _edit(Student? s) async {
    // Dynamic route: the student goes to the form through its constructor.
    final saved = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => StudentEditPage(student: s)),
    );
    if (saved == true) _load();
  }

  Widget _message(BuildContext context, String text, {bool error = false}) {
    final theme = Theme.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 120),
      children: [
        Text(text,
            style: theme.textTheme.titleLarge
                ?.copyWith(color: error ? theme.colorScheme.error : null)),
        const SizedBox(height: 24),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: error ? _load : () => _edit(null),
            icon: Icon(error ? Icons.refresh : Icons.add),
            label: Text(error ? 'Retry' : 'Add the first student'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(null),
        icon: const Icon(Icons.add),
        label: const Text('New student'),
      ),
      appBar: AppBar(title: const Text('Students')),
      body: _loading && _students.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _error.isNotEmpty
                  // A ListView so pull-to-refresh also works on the error.
                  ? _message(context, _error, error: true)
                  : _students.isEmpty
                      ? _message(context, 'No students yet.')
                      : ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
                          children: [
                            for (final s in _students)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Material(
                                  color: cs.surfaceContainerLow,
                                  shape: const RoundedRectangleBorder(
                                      borderRadius: AppTheme.radius),
                                  clipBehavior: Clip.antiAlias,
                                  child: ListTile(
                                    minVerticalPadding: 14,
                                    leading: CircleAvatar(
                                      backgroundColor: cs.primary,
                                      foregroundColor: cs.onPrimary,
                                      child: Text(_initials(s)),
                                    ),
                                    title: Text('${s.firstName} ${s.lastName}',
                                        style: theme.textTheme.titleMedium),
                                    subtitle: Text(
                                        'Born ${formatDate(s.dateBirth)} · #${s.id}'),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      tooltip: 'Delete',
                                      onPressed: () => _delete(s),
                                    ),
                                    onTap: () => _edit(s),
                                  ),
                                ),
                              ),
                          ],
                        ),
            ),
    );
  }

  String _initials(Student s) {
    String first(String v) => v.isEmpty ? '' : v[0].toUpperCase();
    return first(s.firstName) + first(s.lastName);
  }
}
