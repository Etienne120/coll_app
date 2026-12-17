import 'package:flutter/material.dart';

import '../models/student.dart';
import '../services/auth_service.dart';
import '../services/student_service.dart';
import 'welcome_screen.dart';

class StudentScreen extends StatefulWidget {
  const StudentScreen({super.key, this.accountName});

  final String? accountName;

  @override
  State<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends State<StudentScreen> {
  List<Student> students = [];
  bool loading = true;
  String? error;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> loadStudents() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final data = await StudentService.getStudents();

      if (!mounted) return;

      setState(() {
        students = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> saveStudent({Student? student}) async {
    nameController.text = student?.name ?? '';
    emailController.text = student?.email ?? '';
    phoneController.text = student?.phone ?? '';

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(student == null ? 'Register Student' : 'Update Student'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Student Name',
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter student name'
                        : null,
                  ),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (value) =>
                        value == null ||
                            !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value)
                        ? 'Enter valid email'
                        : null,
                  ),
                  TextFormField(
                    controller: phoneController,
                    decoration: const InputDecoration(labelText: 'Phone'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter phone'
                        : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                try {
                  if (student == null) {
                    await StudentService.addStudent(
                      nameController.text.trim(),
                      emailController.text.trim(),
                      phoneController.text.trim(),
                    );
                  } else {
                    await StudentService.updateStudent(
                      student.id,
                      nameController.text.trim(),
                      emailController.text.trim(),
                      phoneController.text.trim(),
                    );
                  }

                  if (!mounted) return;

                  Navigator.pop(dialogContext);
                  await loadStudents();

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        student == null
                            ? 'Student registered successfully'
                            : 'Student updated successfully',
                      ),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(dialogContext)
                      .showSnackBar(SnackBar(content: Text(e.toString())));
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> changePhone(Student student) async {
    final controller = TextEditingController(text: student.phone);

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Change Phone Number'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(labelText: 'New Phone'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (controller.text.trim().isEmpty) return;

                try {
                  await StudentService.patchStudent(
                    student.id,
                    controller.text.trim(),
                  );

                  if (!mounted) return;

                  Navigator.pop(dialogContext);
                  await loadStudents();
                } catch (e) {
                  ScaffoldMessenger.of(dialogContext)
                      .showSnackBar(SnackBar(content: Text(e.toString())));
                }
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );

    controller.dispose();
  }

  Future<void> removeStudent(Student student) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text('Delete ${student.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await StudentService.deleteStudent(student.id);
      await loadStudents();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student deleted successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> signOut() async {
    String? signOutError;
    try {
      await AuthService.logout();
    } catch (error) {
      signOutError = error.toString().replaceFirst('Exception: ', '');
    }

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
    if (signOutError != null) {
      messenger.showSnackBar(SnackBar(content: Text(signOutError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.school_rounded, color: Color(0xFF178C83)),
            SizedBox(width: 10),
            Text(
              'COLLEGIO',
              style: TextStyle(
                color: Color(0xFF142B4A),
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFF7F9FC),
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Refresh students',
            onPressed: loadStudents,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF178C83)),
            )
          : error != null
          ? _ManagementMessage(
              icon: Icons.cloud_off_outlined,
              title: 'Could not load students',
              message: error!,
              actionLabel: 'Try again',
              onAction: loadStudents,
            )
          : RefreshIndicator(
              color: const Color(0xFF178C83),
              onRefresh: loadStudents,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                children: [
                  _ManagementWelcome(accountName: widget.accountName),
                  const SizedBox(height: 20),
                  _StudentCountCard(count: students.length),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Student directory',
                          style: TextStyle(
                            color: Color(0xFF142B4A),
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F4F2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${students.length} ${students.length == 1 ? 'record' : 'records'}',
                          style: const TextStyle(
                            color: Color(0xFF16796F),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (students.isEmpty)
                    _ManagementMessage(
                      icon: Icons.people_outline_rounded,
                      title: 'Your directory is ready',
                      message: 'Add your first student to start organizing campus records.',
                      actionLabel: 'Register a student',
                      onAction: () => saveStudent(),
                    )
                  else
                    ...students.map(
                      (student) => _StudentCard(
                        student: student,
                        onEdit: () => saveStudent(student: student),
                        onChangePhone: () => changePhone(student),
                        onDelete: () => removeStudent(student),
                      ),
                    ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => saveStudent(),
        backgroundColor: const Color(0xFF178C83),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add student'),
      ),
    );
  }
}

class _ManagementWelcome extends StatelessWidget {
  const _ManagementWelcome({required this.accountName});

  final String? accountName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF142B4A), Color(0xFF205B70)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF142B4A).withValues(alpha: 0.16),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'CAMPUS MANAGEMENT',
              style: TextStyle(
                color: Color(0xFFBDEAE2),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            accountName == null
                ? 'Student management'
                : 'Welcome, $accountName',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              height: 1.15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Keep your campus community organized. Manage student records all in one place.',
            style: TextStyle(
              color: Color(0xFFD8E5ED),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentCountCard extends StatelessWidget {
  const _StudentCountCard({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7ECF2)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F4F2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.groups_2_rounded, color: Color(0xFF178C83)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: const TextStyle(
                    color: Color(0xFF142B4A),
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text(
                  'Students in your directory',
                  style: TextStyle(color: Color(0xFF667085), fontSize: 13),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF178C83),
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _StudentCard extends StatelessWidget {
  const _StudentCard({
    required this.student,
    required this.onEdit,
    required this.onChangePhone,
    required this.onDelete,
  });

  final Student student;
  final VoidCallback onEdit;
  final VoidCallback onChangePhone;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final initials = student.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE7ECF2)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: const Color(0xFFE8F4F2),
          child: Text(
            initials.isEmpty ? '?' : initials,
            style: const TextStyle(
              color: Color(0xFF16796F),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(
          student.name,
          style: const TextStyle(
            color: Color(0xFF142B4A),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            '${student.email}\n${student.phone}',
            style: const TextStyle(
              color: Color(0xFF667085),
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          tooltip: 'Student actions',
          onSelected: (value) {
            if (value == 'edit') {
              onEdit();
            } else if (value == 'phone') {
              onChangePhone();
            } else if (value == 'delete') {
              onDelete();
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'edit',
              child: ListTile(
                dense: true,
                leading: Icon(Icons.edit_outlined),
                title: Text('Edit details'),
              ),
            ),
            PopupMenuItem(
              value: 'phone',
              child: ListTile(
                dense: true,
                leading: Icon(Icons.phone_outlined),
                title: Text('Change phone'),
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: ListTile(
                dense: true,
                leading: Icon(Icons.delete_outline, color: Color(0xFFB42318)),
                title: Text('Delete student'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManagementMessage extends StatelessWidget {
  const _ManagementMessage({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE7ECF2)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 38, color: const Color(0xFF178C83)),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF142B4A),
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF667085),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onAction,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF178C83),
              foregroundColor: Colors.white,
            ),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}


