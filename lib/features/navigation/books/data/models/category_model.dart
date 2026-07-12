import 'package:flutter/material.dart';
import '../../domain/entities/category_entity.dart';
 
const List<Color> _categoryColors = [
  Color(0xFFE53935), // Novel - Red
  Color(0xFF43A047), // Inspirational - Green
  Color(0xFF00ACC1), // Comedy - Teal
  Color(0xFFFF8F00), // Society - Orange
  Color(0xFF1E88E5), // Bisnis - Blue
  Color(0xFFAD1457), // Parenting - Pink
  Color(0xFF8E24AA), // Cerita - Purple
  Color(0xFF6D4C41), // Fiksi - Brown
];
 
class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.name,
    required super.color,
    super.imageUrl,
  });
 
  factory CategoryModel.fromJson(Map<String, dynamic> json, int index) {
    return CategoryModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      color: _categoryColors[index % _categoryColors.length],
      imageUrl: json['image'] ?? json['cover_image'],
    );
  }
}