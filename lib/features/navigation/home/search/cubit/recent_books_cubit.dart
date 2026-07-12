// lib/features/navigation/home/search/cubit/recent_books_cubit.dart

import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecentBooksCubit extends Cubit<List<Map<String, dynamic>>> {
  static const String _storageKey = 'recent_books';

  RecentBooksCubit() : super([]) {
    _loadFromStorage(); // ← يحمل البيانات المحفوظة عند فتح التطبيق
  }

  Future<void> _loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);

    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final List<dynamic> decoded = jsonDecode(jsonString);
        final books = decoded
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        emit(books);
      } catch (e) {
        // لو حصل خطأ في الـ decode، نسيب القائمة فاضية
        emit([]);
      }
    }
  }

  Future<void> _saveToStorage(List<Map<String, dynamic>> books) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(books);
    await prefs.setString(_storageKey, jsonString);
  }

  void addBook(Map<String, dynamic> book) {
    final updated = List<Map<String, dynamic>>.from(state);
    updated.removeWhere((e) => e['id']?.toString() == book['id']?.toString());
    updated.insert(0, book);

    // ← اختياري بس مفيد: حدّي العدد بـ 10 مثلاً عشان مايزدش بلا حدود
    final limited = updated.take(10).toList();

    emit(limited);
    _saveToStorage(limited); // ← يحفظ كل تغيير فوراً
  }

  void removeBook(String id) {
    final updated = List<Map<String, dynamic>>.from(state)
      ..removeWhere((e) => e['id']?.toString() == id);
    emit(updated);
    _saveToStorage(updated);
  }

  void clear() {
    emit([]);
    _saveToStorage([]);
  }
}
