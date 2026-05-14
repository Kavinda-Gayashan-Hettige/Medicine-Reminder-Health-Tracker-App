import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants.dart';
import '../../models/health_record.dart';
import '../../services/database_service.dart';
import '../../services/notification_service.dart';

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

  // Health metrics controllers
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  final _heartRateController = TextEditingController();
  final _bloodSugarController = TextEditingController();
  final _temperatureController = TextEditingController();
  final _heightController = TextEditingController();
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
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                              hintText: 'C',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _heightController,
                            decoration: const InputDecoration(
                              labelText: 'Height',
                              hintText: 'cm',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _weightController,
                      decoration: const InputDecoration(
                        labelText: 'Weight',
                        hintText: 'kg',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    if (_calculateBmi(
                            _readOptionalNumber(_weightController),
                            _readOptionalNumber(_heightController)) !=
                        null)
                      Card(
                        color: AppColors.secondary.withAlpha(20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'BMI',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _formatValue(
                                  _calculateBmi(
                                      _readOptionalNumber(_weightController),
                                      _readOptionalNumber(_heightController))!
                                      .toDouble(),
                                ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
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
            child:
                Text('No health records found. Add some records to see charts!'),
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
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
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
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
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
              const SizedBox(height: 16),
              Text(
                'Saved Records',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              ...records.map(_buildHealthRecordCard),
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
      final weight = _readOptionalNumber(_weightController);
      final heightCm = _readOptionalNumber(_heightController);
      final bmiValue = _calculateBmi(weight, heightCm);

      final record = HealthRecord(
        userId: widget.userId,
        date: _selectedDate,
        bloodPressureSystolic: _readOptionalNumber(_systolicController),
        bloodPressureDiastolic: _readOptionalNumber(_diastolicController),
        heartRate: _readOptionalNumber(_heartRateController),
        bloodSugar: _readOptionalNumber(_bloodSugarController),
        temperature: _readOptionalNumber(_temperatureController),
        heightCm: heightCm,
        weight: weight,
        bmi: bmiValue,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      );

      await widget.databaseService.addHealthRecord(record);

      final alerts = _buildHealthAlerts(record);
      if (alerts.isNotEmpty) {
        await NotificationService.showInstantNotification(
          id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
          title: 'Health Alert',
          body: alerts.join('\n'),
          payload: 'health_alert',
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              alerts.isEmpty
                  ? 'Health record saved!'
                  : 'Health record saved. ${alerts.length} alert(s) found.',
            ),
            backgroundColor: alerts.isEmpty ? null : AppColors.danger,
          ),
        );

        DefaultTabController.of(context).animateTo(1);
      }
    }
  }

  Widget _buildHealthRecordCard(HealthRecord record) {
    final values = <String>[
      if (record.bloodPressureSystolic != null)
        'Systolic BP: ${_formatValue(record.bloodPressureSystolic!)} mmHg',
      if (record.bloodPressureDiastolic != null)
        'Diastolic BP: ${_formatValue(record.bloodPressureDiastolic!)} mmHg',
      if (record.heartRate != null)
        'Heart Rate: ${_formatValue(record.heartRate!)} bpm',
      if (record.bloodSugar != null)
        'Blood Sugar: ${_formatValue(record.bloodSugar!)} mg/dL',
      if (record.temperature != null)
        'Temperature: ${_formatValue(record.temperature!)} C',
      if (record.weight != null) 'Weight: ${_formatValue(record.weight!)} kg',
      if (record.heightCm != null) 'Height: ${_formatValue(record.heightCm!)} cm',
      if (record.bmi != null) 'BMI: ${_formatValue(record.bmi!)}',
      if (record.notes != null && record.notes!.trim().isNotEmpty)
        'Notes: ${record.notes}',
    ];

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: const Icon(Icons.monitor_heart, color: AppColors.primary),
        title: Text(DateFormat('yyyy-MM-dd').format(record.date)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(values.isEmpty ? 'No values recorded' : values.join('\n')),
        ),
        trailing: IconButton(
          tooltip: 'Delete record',
          icon: const Icon(Icons.delete_outline, color: AppColors.danger),
          onPressed: record.id == null
              ? null
              : () => _confirmDeleteHealthRecord(record),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteHealthRecord(HealthRecord record) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Health Record'),
        content: Text(
          'Delete the record from ${DateFormat('yyyy-MM-dd').format(record.date)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || record.id == null) {
      return;
    }

    try {
      await widget.databaseService.deleteHealthRecord(record.id!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Health record deleted')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete record: $error')),
        );
      }
    }
  }

  double? _readOptionalNumber(TextEditingController controller) {
    final text = controller.text.trim();
    if (text.isEmpty) return null;
    return double.tryParse(text);
  }

  List<String> _buildHealthAlerts(HealthRecord record) {
    final alerts = <String>[];

    final systolic = record.bloodPressureSystolic;
    final diastolic = record.bloodPressureDiastolic;
    if (systolic != null && systolic < 90) {
      alerts.add('Systolic BP is low: ${_formatValue(systolic)} mmHg');
    } else if (systolic != null && systolic >= 140) {
      alerts.add('Systolic BP is high: ${_formatValue(systolic)} mmHg');
    }

    if (diastolic != null && diastolic < 60) {
      alerts.add('Diastolic BP is low: ${_formatValue(diastolic)} mmHg');
    } else if (diastolic != null && diastolic >= 90) {
      alerts.add('Diastolic BP is high: ${_formatValue(diastolic)} mmHg');
    }

    final heartRate = record.heartRate;
    if (heartRate != null && heartRate < 60) {
      alerts.add('Heart rate is low: ${_formatValue(heartRate)} bpm');
    } else if (heartRate != null && heartRate > 100) {
      alerts.add('Heart rate is high: ${_formatValue(heartRate)} bpm');
    }

    final bloodSugar = record.bloodSugar;
    if (bloodSugar != null && bloodSugar < 70) {
      alerts.add('Blood sugar is low: ${_formatValue(bloodSugar)} mg/dL');
    } else if (bloodSugar != null && bloodSugar > 180) {
      alerts.add('Blood sugar is high: ${_formatValue(bloodSugar)} mg/dL');
    }

    final temperature = record.temperature;
    if (temperature != null && temperature < 35) {
      alerts.add('Temperature is low: ${_formatValue(temperature)} C');
    } else if (temperature != null && temperature >= 38) {
      alerts.add('Temperature is high: ${_formatValue(temperature)} C');
    }

    final weight = record.weight;
    if (weight != null && weight < 35) {
      alerts.add('Weight is very low: ${_formatValue(weight)} kg');
    } else if (weight != null && weight > 150) {
      alerts.add('Weight is very high: ${_formatValue(weight)} kg');
    }

    final bmi = record.bmi;
    if (bmi != null) {
      if (bmi < 18.5) {
        alerts.add('BMI is low (${_formatValue(bmi)}): underweight');
      } else if (bmi >= 25 && bmi < 30) {
        alerts.add('BMI is high (${_formatValue(bmi)}): overweight');
      } else if (bmi >= 30) {
        alerts.add('BMI is very high (${_formatValue(bmi)}): obese');
      }
    }

    return alerts;
  }

  double? _calculateBmi(double? weight, double? heightCm) {
    if (weight == null || heightCm == null || heightCm <= 0) {
      return null;
    }
    final heightMeters = heightCm / 100;
    if (heightMeters <= 0) {
      return null;
    }
    return weight / (heightMeters * heightMeters);
  }

  String _formatValue(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
  }

  @override
  void dispose() {
    _systolicController.dispose();
    _diastolicController.dispose();
    _heartRateController.dispose();
    _bloodSugarController.dispose();
    _temperatureController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

