import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

 
class CategoryEntity extends Equatable {
  final String id;
  final String name;
  final Color color;
  final String? imageUrl;
 
  const CategoryEntity({
    required this.id,
    required this.name,
    required this.color,
    this.imageUrl,
  });
 
  @override
  List<Object?> get props => [id, name, color, imageUrl];
}