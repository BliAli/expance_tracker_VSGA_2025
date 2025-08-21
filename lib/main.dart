import 'package:expense_tracker/app.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  await Supabase.initialize(
    url: "https://kpttunamavwrirlgtwop.supabase.co",
    anonKey:
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtwdHR1bmFtYXZ3cmlybGd0d29wIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTU0OTM1MTksImV4cCI6MjA3MTA2OTUxOX0.tFMT3HaD8isk_I_kOhNhFXqQjZQUndN_RrJ_jA3uRYw",
  );
  runApp(const ExpenseTracker());
}
