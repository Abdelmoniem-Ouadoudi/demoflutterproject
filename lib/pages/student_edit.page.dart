import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/student.service.dart';
import '../theme.dart';

class StudentEditPage extends StatefulWidget {
  // No student = create a new one (POST), else edit it (PUT).
  const StudentEditPage({super.key, this.student});

  final Student? student;

  @override
  State<StudentEditPage> createState() => _StudentEditPageState();
}

class _StudentEditPageState extends State<StudentEditPage> {
  final _form = GlobalKey<FormState>();
  late final _isNew = widget.student == null;
  late final _firstName = TextEditingController(text: widget.student?.firstName);
  late final _lastName = TextEditingController(text: widget.student?.lastName);
  late DateTime _dateBirth = widget.student?.dateBirth ?? DateTime(2000);
  bool _saving = false;

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dateBirth,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _dateBirth = d);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final errorColor = Theme.of(context).colorScheme.error;
    try {
      final s = Student(
        id: widget.student?.id,
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        dateBirth: _dateBirth,
      );
      final service = StudentService();
      _isNew ? await service.create(s) : await service.update(s);
      messenger.showSnackBar(SnackBar(
          content: Text(_isNew ? 'Student created' : 'Student saved')));
      if (mounted) Navigator.pop(context, true); // the list refreshes
    } catch (e) {
      messenger.showSnackBar(SnackBar(
          content: Text('Save failed: $e'),
          backgroundColor: errorColor));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'New student' : 'Student ${widget.student!.id}'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            TextFormField(
              controller: _firstName,
              validator: _required,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'First name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _lastName,
              validator: _required,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Last name'),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pickDate,
              borderRadius: AppTheme.radius,
              child: InputDecorator(
                decoration: const InputDecoration(
                    labelText: 'Birth date',
                    suffixIcon: Icon(Icons.calendar_month)),
                child: Text(formatDate(_dateBirth)),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.check),
                label: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
