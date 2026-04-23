import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants.dart';
import '../../models/health_record.dart';
import '../../services/database_service.dart';

class HealthTrackerScreen extends StatefulWidget {
  final String userId;
  final DatabaseService databaseService;

  const HealthTrackerScreen({
    super.key,
    required this.userId,
    required this.databaseService,
  });

  @override
  State<HealthTrackerScreen> createState() => _HealthTrackerScreenState();
}

class _HealthTrackerScreenState extends State<HealthTrackerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now();
  final String? _selectedMetric = 'Blood Pressure';
  
  // Health metrics controllers
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  final _heartRateController = TextEditingController();
  final _bloodSugarController = TextEditingController();
  final _temperatureController = TextEditingController();
  final _weightController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: Column(
          children: [
            Container(
              color: AppColors.primary,
              child: const TabBar(
                tabs: [
                  Tab(icon: Icon(Icons.add), text: 'Add Record'),
                  Tab(icon: Icon(Icons.show_chart), text: 'View Charts'),
                ],
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildAddRecordTab(),
                  _buildChartsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddRecordTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            ListTile(
              title: const Text('Select Date'),
              subtitle: Text(DateFormat('yyyy-MM-dd').format(_selectedDate)),
              leading: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() => _selectedDate = date);
                }
              },
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Vital Signs',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _systolicController,
                            decoration: const InputDecoration(
                              labelText: 'Systolic BP',
                              hintText: 'mmHg',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _diastolicController,
                            decoration: const InputDecoration(
                              labelText: 'Diastolic BP',
                              hintText: 'mmHg',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _heartRateController,
                      decoration: const InputDecoration(
                        labelText: 'Heart Rate',
                        hintText: 'bpm',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _bloodSugarController,
                      decoration: const InputDecoration(
                        labelText: 'Blood Sugar',
                        hintText: 'mg/dL',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _temperatureController,
                            decoration: const InputDecoration(
                              labelText: 'Temperature',
                              hintText: '°C',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _weightController,
                            decoration: const InputDecoration(
                              labelText: 'Weight',
                              hintText: 'kg',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveHealthRecord,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Save Health Record'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartsTab() {
    return StreamBuilder(
      stream: widget.databaseService.getHealthRecordsByDateRange(
        widget.userId,
        DateTime.now().subtract(const Duration(days: 30)),
        DateTime.now(),
      ),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final records = snapshot.data ?? [];

        if (records.isEmpty) {
          return const Center(
            child: Text('No health records found. Add some records to see charts!'),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Blood Pressure Trend',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 300,
                        child: LineChart(
                          _buildBloodPressureChart(records),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Heart Rate Trend',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 300,
                        child: LineChart(
                          _buildHeartRateChart(records),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  LineChartData _buildBloodPressureChart(List<HealthRecord> records) {
    List<FlSpot> systolicSpots = [];
    List<FlSpot> diastolicSpots = [];
    
    for (int i = 0; i < records.length; i++) {
      final record = records[i];
      if (record.bloodPressureSystolic != null) {
        systolicSpots.add(FlSpot(i.toDouble(), record.bloodPressureSystolic!));
      }
      if (record.bloodPressureDiastolic != null) {
        diastolicSpots.add(FlSpot(i.toDouble(), record.bloodPressureDiastolic!));
      }
    }

    return LineChartData(
      gridData: const FlGridData(show: true),
      titlesData: const FlTitlesData(show: true),
      borderData: FlBorderData(show: true),
      lineBarsData: [
        LineChartBarData(
          spots: systolicSpots,
          isCurved: true,
          color: AppColors.danger,
          barWidth: 3,
          dotData: const FlDotData(show: true),
        ),
        LineChartBarData(
          spots: diastolicSpots,
          isCurved: true,
          color: AppColors.primary,
          barWidth: 3,
          dotData: const FlDotData(show: true),
        ),
      ],
    );
  }

  LineChartData _buildHeartRateChart(List<HealthRecord> records) {
    List<FlSpot> spots = [];
    
    for (int i = 0; i < records.length; i++) {
      final record = records[i];
      if (record.heartRate != null) {
        spots.add(FlSpot(i.toDouble(), record.heartRate!));
      }
    }

    return LineChartData(
      gridData: const FlGridData(show: true),
      titlesData: const FlTitlesData(show: true),
      borderData: FlBorderData(show: true),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: AppColors.secondary,
          barWidth: 3,
          dotData: const FlDotData(show: true),
        ),
      ],
    );
  }

  Future<void> _saveHealthRecord() async {
    if (_formKey.currentState!.validate()) {
      final record = HealthRecord(
        userId: widget.userId,
        date: _selectedDate,
        bloodPressureSystolic: _systolicController.text.isNotEmpty 
            ? double.parse(_systolicController.text) : null,
        bloodPressureDiastolic: _diastolicController.text.isNotEmpty 
            ? double.parse(_diastolicController.text) : null,
        heartRate: _heartRateController.text.isNotEmpty 
            ? double.parse(_heartRateController.text) : null,
        bloodSugar: _bloodSugarController.text.isNotEmpty 
            ? double.parse(_bloodSugarController.text) : null,
        temperature: _temperatureController.text.isNotEmpty 
            ? double.parse(_temperatureController.text) : null,
        weight: _weightController.text.isNotEmpty 
            ? double.parse(_weightController.text) : null,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      );

      await widget.databaseService.addHealthRecord(record);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Health record saved!')),
        );
        
        // Clear form
        _systolicController.clear();
        _diastolicController.clear();
        _heartRateController.clear();
        _bloodSugarController.clear();
        _temperatureController.clear();
        _weightController.clear();
        _notesController.clear();
      }
    }
  }

  @override
  void dispose() {
    _systolicController.dispose();
    _diastolicController.dispose();
    _heartRateController.dispose();
    _bloodSugarController.dispose();
    _temperatureController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}