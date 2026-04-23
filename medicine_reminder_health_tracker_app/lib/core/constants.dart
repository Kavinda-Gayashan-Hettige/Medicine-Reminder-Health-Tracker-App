import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF4CAF50);
  static const Color secondary = Color(0xFF2196F3);
  static const Color danger = Color(0xFFF44336);
  static const Color warning = Color(0xFFFF9800);
  static const Color background = Color(0xFFF5F5F5);
  static const Color cardBackground = Colors.white;
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
}

class AppStrings {
  static const String appName = 'Medicine Tracker';
  static const String login = 'Login';
  static const String signup = 'Sign Up';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String name = 'Full Name';
  static const String addMedicine = 'Add Medicine';
  static const String editMedicine = 'Edit Medicine';
  static const String medicineName = 'Medicine Name';
  static const String dosage = 'Dosage';
  static const String frequency = 'Frequency';
  static const String startDate = 'Start Date';
  static const String endDate = 'End Date';
  static const String reminderTime = 'Reminder Time';
  static const String notes = 'Notes';
}

class MedicineFrequency {
  static const String onceDaily = 'Once Daily';
  static const String twiceDaily = 'Twice Daily';
  static const String thriceDaily = 'Thrice Daily';
  static const String everyOtherDay = 'Every Other Day';
  static const String weekly = 'Weekly';
  static const List<String> options = [
    onceDaily,
    twiceDaily,
    thriceDaily,
    everyOtherDay,
    weekly,
  ];
}