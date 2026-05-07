import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../models/medicine.dart';
import '../../services/database_service.dart';
import '../../services/notification_service.dart';

class AddMedicineScreen extends StatefulWidget {
  final String userId;
  final DatabaseService databaseService;
  final Medicine? medicine;

  const AddMedicineScreen({
    super.key,
    required this.userId,
    required this.databaseService,
    this.medicine,
  });

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedFrequency = MedicineFrequency.onceDaily;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  List<TimeOfDay> _reminderTimes = [TimeOfDay.now()];

  bool _isLoading = false;

  int _notificationIdFor(String medicineId, int index) {
    return int.parse('${medicineId.hashCode.abs()}$index') % 2147483647;
  }

  @override
  void initState() {
    super.initState();
    if (widget.medicine != null) {
      _nameController.text = widget.medicine!.name;
      _dosageController.text = widget.medicine!.dosage;
      _notesController.text = widget.medicine!.notes ?? '';
      _selectedFrequency = widget.medicine!.frequency;
      _startDate = widget.medicine!.startDate;
      _endDate = widget.medicine!.endDate;
      _reminderTimes = widget.medicine!.reminderTimes
          .map((t) => TimeOfDay.fromDateTime(t))
          .toList();
    }
  }

  Future<void> _saveMedicine() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final medicineId = widget.medicine?.id ??
          DateTime.now().millisecondsSinceEpoch.toString();
      final reminderDateTimes = _reminderTimes
          .map(
            (time) => DateTime(
              _startDate.year,
              _startDate.month,
              _startDate.day,
              time.hour,
              time.minute,
            ),
          )
          .toList();

      final medicine = Medicine(
        id: medicineId,
        userId: widget.userId,
        name: _nameController.text,
        dosage: _dosageController.text,
        frequency: _selectedFrequency,
        startDate: _startDate,
        endDate: _endDate,
        reminderTimes: reminderDateTimes,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        createdAt: DateTime.now(),
      );
      
      if (widget.medicine == null) {
        await widget.databaseService.addMedicine(medicine);
      } else {
        await widget.databaseService.updateMedicine(medicine);
      }

      await NotificationService.cancelNotificationsByIds(
        List.generate(10, (index) => _notificationIdFor(medicineId, index)),
      );

      for (int i = 0; i < reminderDateTimes.length; i++) {
        final notificationId = _notificationIdFor(medicineId, i);
        final reminderTime = reminderDateTimes[i];
        DateTime scheduleTime = DateTime(
          reminderTime.year,
          reminderTime.month,
          reminderTime.day,
          reminderTime.hour,
          reminderTime.minute,
        );

        if (scheduleTime.isBefore(DateTime.now())) {
          scheduleTime = scheduleTime.add(const Duration(days: 1));
        }

        await NotificationService.scheduleNotification(
          id: notificationId,
          title: 'Medicine Reminder',
          body:
              'Time to take ${_nameController.text}\nDosage: ${_dosageController.text}',
          scheduledTime: scheduleTime,
          payload: 'medicine_${medicine.id}_$i',
        );
      }

      if (mounted) {
        setState(() => _isLoading = false);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Medicine added with reminders!')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.medicine == null
              ? AppStrings.addMedicine
              : AppStrings.editMedicine,
        ),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: AppStrings.medicineName,
                  prefixIcon: const Icon(Icons.medication),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter medicine name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dosageController,
                decoration: InputDecoration(
                  labelText: AppStrings.dosage,
                  prefixIcon: const Icon(Icons.science),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter dosage';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedFrequency,
                decoration: InputDecoration(
                  labelText: AppStrings.frequency,
                  prefixIcon: const Icon(Icons.timer),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: MedicineFrequency.options.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedFrequency = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text(AppStrings.startDate),
                subtitle: Text(DateFormat('yyyy-MM-dd').format(_startDate)),
                leading: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _startDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    setState(() => _startDate = date);
                  }
                },
              ),
              ListTile(
                title: const Text(AppStrings.endDate),
                subtitle: Text(_endDate != null
                    ? DateFormat('yyyy-MM-dd').format(_endDate!)
                    : 'Not set'),
                leading: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _endDate ?? _startDate,
                    firstDate: _startDate,
                    lastDate: _startDate.add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    setState(() => _endDate = date);
                  }
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Reminder Times',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ..._reminderTimes.asMap().entries.map((entry) {
                int idx = entry.key;
                TimeOfDay time = entry.value;
                return ListTile(
                  title: Text('Reminder ${idx + 1}'),
                  subtitle: Text(time.format(context)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: AppColors.danger),
                    onPressed: () {
                      setState(() {
                        _reminderTimes.removeAt(idx);
                      });
                    },
                  ),
                  onTap: () async {
                    final newTime = await showTimePicker(
                      context: context,
                      initialTime: time,
                    );
                    if (newTime != null) {
                      setState(() {
                        _reminderTimes[idx] = newTime;
                      });
                    }
                  },
                );
              }),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _reminderTimes.add(TimeOfDay.now());
                  });
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Another Reminder'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: AppStrings.notes,
                  prefixIcon: const Icon(Icons.note),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveMedicine,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : Text(
                          widget.medicine == null
                              ? 'Add Medicine'
                              : 'Update Medicine',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
