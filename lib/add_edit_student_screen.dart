import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'main.dart';

class AddEditStudentScreen extends StatefulWidget {
  final Student? student;

  const AddEditStudentScreen({super.key, this.student});

  @override
  _AddEditStudentScreenState createState() => _AddEditStudentScreenState();
}

class _AddEditStudentScreenState extends State<AddEditStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _studentIdController;
  late TextEditingController _fullNameController;
  late TextEditingController _dateOfBirthController;
  late TextEditingController _classNameController;
  late TextEditingController _majorController;
  late TextEditingController _emailController;
  String _gender = 'Male';
  String _status = 'Studying';

  @override
  void initState() {
    super.initState();
    _studentIdController = TextEditingController(text: widget.student?.studentId ?? '');
    _fullNameController = TextEditingController(text: widget.student?.fullName ?? '');
    _dateOfBirthController = TextEditingController(text: widget.student?.dateOfBirth ?? '');
    _classNameController = TextEditingController(text: widget.student?.className ?? '');
    _majorController = TextEditingController(text: widget.student?.major ?? '');
    _emailController = TextEditingController(text: widget.student?.email ?? '');
    _gender = widget.student?.gender ?? 'Male';
    _status = widget.student?.status ?? 'Studying';
  }

  Future<void> saveStudent() async {
    if (_formKey.currentState!.validate()) {
      final student = {
        'student_id': _studentIdController.text,
        'full_name': _fullNameController.text,
        'date_of_birth': _dateOfBirthController.text,
        'gender': _gender,
        'class_name': _classNameController.text,
        'major': _majorController.text,
        'email': _emailController.text,
        'status': _status,
      };

      try {
        final response = widget.student == null
            ? await http.post(
          Uri.parse('http://localhost:3001/students'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(student),
        )
            : await http.put(
          Uri.parse('http://localhost:3000/students/${widget.student!.studentId}'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(student),
        );

        if (mounted) {
          if (response.statusCode == 201 || response.statusCode == 200) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Lưu sinh viên thành công')),
            );
            Navigator.pop(context);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Lỗi khi lưu sinh viên: ${response.body}')),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi kết nối: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.student == null ? 'Thêm sinh viên' : 'Sửa sinh viên'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _studentIdController,
                  decoration: const InputDecoration(
                    labelText: 'Mã số sinh viên',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập mã số sinh viên';
                    }
                    if (value.length > 10) {
                      return 'Mã số sinh viên tối đa 10 ký tự';
                    }
                    return null;
                  },
                  enabled: widget.student == null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _fullNameController,
                  decoration: const InputDecoration(
                    labelText: 'Họ tên',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập họ tên';
                    }
                    if (value.length < 2) {
                      return 'Họ tên phải có ít nhất 2 ký tự';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _dateOfBirthController,
                  decoration: const InputDecoration(
                    labelText: 'Ngày sinh (YYYY-MM-DD)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập ngày sinh';
                    }
                    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
                      return 'Ngày sinh phải có định dạng YYYY-MM-DD';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _gender,
                  decoration: const InputDecoration(
                    labelText: 'Giới tính',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Male', 'Female', 'Other']
                      .map((gender) => DropdownMenuItem(value: gender, child: Text(gender)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _gender = value);
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _classNameController,
                  decoration: const InputDecoration(
                    labelText: 'Lớp',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập lớp';
                    }
                    if (value.length > 20) {
                      return 'Tên lớp tối đa 20 ký tự';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _majorController,
                  decoration: const InputDecoration(
                    labelText: 'Chuyên ngành',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập chuyên ngành';
                    }
                    if (value.length > 50) {
                      return 'Chuyên ngành tối đa 50 ký tự';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập email';
                    }
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                      return 'Email không hợp lệ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration: const InputDecoration(
                    labelText: 'Trạng thái',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Studying', 'Graduated']
                      .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _status = value);
                    }
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: saveStudent,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  ),
                  child: Text(widget.student == null ? 'Thêm' : 'Cập nhật',
                      style: const TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _studentIdController.dispose();
    _fullNameController.dispose();
    _dateOfBirthController.dispose();
    _classNameController.dispose();
    _majorController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}
