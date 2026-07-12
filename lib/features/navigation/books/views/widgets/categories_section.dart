import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:learnova/features/navigation/books/domain/entities/category_entity.dart';
 
class CategoriesSection extends StatelessWidget {
  final List<CategoryEntity> categories;
 
  const CategoriesSection({super.key, required this.categories});
 
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final cat = categories[index];
          return _CategoryChip(category: cat);
        },
      ),
    );
  }
}
 
class _CategoryChip extends StatelessWidget {
  final CategoryEntity category;
 
  const _CategoryChip({required this.category});
 
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate to category books
      },
      child: Container(
        width: 72,
        decoration: BoxDecoration(
          color: category.color,
          borderRadius: BorderRadius.circular(10),
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // Background image if exists
            if (category.imageUrl != null)
              Positioned(
                right: -10,
                bottom: -4,
                child: Opacity(
                  opacity: 0.35,
                  child: CachedNetworkImage(
                    imageUrl: category.imageUrl!,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => const SizedBox(),
                  ),
                ),
              ),
            // Label
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                category.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
 