import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'main.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  _ReportScreenState createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late int totalStudents;
  late List<Map<String, dynamic>> byClass;
  late List<Map<String, dynamic>> byStatus;
  late List<Student> allStudents;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as List<Student>?;
    allStudents = args ?? [];
    calculateReport();
  }

  void calculateReport() {
    if (mounted) {
      setState(() {
        totalStudents = allStudents.length;
        byClass = allStudents
            .map((student) => student.className)
            .toSet()
            .map((className) => {
          'class_name': className,
          'count': allStudents.where((s) => s.className == className).length,
        })
            .toList();
        byStatus = allStudents
            .map((student) => student.status)
            .toSet()
            .map((status) => {
          'status': status,
          'count': allStudents.where((s) => s.status == status).length,
        })
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Báo cáo thống kê')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tổng số sinh viên: $totalStudents',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              const Text('Số sinh viên theo lớp', style: TextStyle(fontSize: 16)),
              SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    barGroups: byClass.asMap().entries.map((entry) => BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: (entry.value['count'] ?? 0).toDouble(),
                          color: Colors.teal,
                          width: 20,
                        ),
                      ],
                    )).toList(),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            return SideTitleWidget(
                              axisSide: meta.axisSide,
                              child: Text(
                                byClass.length > index ? (byClass[index]['class_name'] ?? '') : '',
                                style: const TextStyle(fontSize: 12),
                                textAlign: TextAlign.center,
                              ),
                            );
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Số sinh viên theo trạng thái', style: TextStyle(fontSize: 16)),
              SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sections: byStatus.asMap().entries.map((entry) => PieChartSectionData(
                      value: (entry.value['count'] ?? 0).toDouble(),
                      title:
                      '${entry.value['status'] ?? ''}\n${entry.value['count'] ?? 0}',
                      color: entry.key == 0 ? Colors.teal : Colors.orange,
                      radius: 80,
                      titleStyle: const TextStyle(fontSize: 12, color: Colors.white),
                    )).toList(),
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
