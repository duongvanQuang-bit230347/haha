import 'package:flutter/material.dart';
import 'main.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Student> filteredStudents = [];
  String keyword = '';
  late List<Student> allStudents;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as List<Student>?;
    allStudents = args ?? [];
    filteredStudents = allStudents;
  }

  void filterStudents(String keyword) {
    if (mounted) {
      setState(() {
        filteredStudents = allStudents
            .where((student) =>
        student.fullName.toLowerCase().contains(keyword.toLowerCase()) ||
            student.studentId.toLowerCase().contains(keyword.toLowerCase()))
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tìm kiếm sinh viên')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Nhập tên sinh viên',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                keyword = value;
                filterStudents(value);
              },
            ),
            const SizedBox(height: 20),
            Expanded(
              child: filteredStudents.isEmpty
                  ? const Center(child: Text('Không tìm thấy sinh viên'))
                  : ListView.builder(
                itemCount: filteredStudents.length,
                itemBuilder: (context, index) {
                  final student = filteredStudents[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: ListTile(
                      title: Text(student.fullName,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          'MSSV: ${student.studentId} | Lớp: ${student.className} | Trạng thái: ${student.status}'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
