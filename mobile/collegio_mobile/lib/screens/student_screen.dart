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
          title: Text(student == null
              ? 'Register Student'
              : 'Update Student'),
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
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Enter student name'
                            : null,
                  ),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                    ),
                    validator: (value) =>
                        value == null ||
                                !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                                    .hasMatch(value)
                            ? 'Enter valid email'
                            : null,
                  ),
                  TextFormField(
                    controller: phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Phone',
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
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
                      content: Text(student == null
                          ? 'Student registered successfully'
                          : 'Student updated successfully'),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text(e.toString())),
                  );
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
            decoration: const InputDecoration(
              labelText: 'New Phone',
            ),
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
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text(e.toString())),
                  );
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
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
        title: Text(
          widget.accountName == null
              ? 'Collegio Santo Antonio Maria Zaccaria'
              : 'Welcome, ${widget.accountName}',
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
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
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(error!),
                      ElevatedButton(
                        onPressed: loadStudents,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : students.isEmpty
                  ? const Center(child: Text('No students registered'))
                  : ListView.builder(
                      itemCount: students.length,
                      itemBuilder: (context, index) {
                        final student = students[index];

                        return Card(
                          margin: const EdgeInsets.all(8),
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.person),
                            ),
                            title: Text(student.name),
                            subtitle: Text(
                              '${student.email}\n${student.phone}',
                            ),
                            isThreeLine: true,
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  saveStudent(student: student);
                                } else if (value == 'patch') {
                                  changePhone(student);
                                } else if (value == 'delete') {
                                  removeStudent(student);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit (PUT)'),
                                ),
                                PopupMenuItem(
                                  value: 'patch',
                                  child: Text('Change Phone (PATCH)'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => saveStudent(),
        child: const Icon(Icons.add),
      ),
    );
  }
}