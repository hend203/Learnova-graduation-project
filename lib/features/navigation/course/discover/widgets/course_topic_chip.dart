// lib/features/navigation/course/discover/widgets/course_topic_chip.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// الصور المحلية للتكرار
const List<String> _localImages = [
  'assets/images/1.png',
  'assets/images/2.png',
  'assets/images/3.png',
];

class CourseTopicChip extends StatelessWidget {
  final Map<String, dynamic> topic;
  final Gradient gradient;
  final VoidCallback onTap;
  final int index;

  const CourseTopicChip({
    super.key,
    required this.topic,
    required this.gradient,
    required this.onTap,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final localImage = _localImages[index % 3];

    return Padding(
      padding: EdgeInsets.only(right: 12.w),
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: SizedBox(
            width: 130.w,
            height: 184.h,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(decoration: BoxDecoration(gradient: gradient)),
                Positioned(
                  bottom: 0.h,
                  right: 0.w,
                  width: 70.w,
                  height: 70.h,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: Image.asset(localImage, fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  top: 12.h,
                  left: 12.w,
                  right: 12.w,
                  child: Text(
                    topic['name'] ?? '',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
