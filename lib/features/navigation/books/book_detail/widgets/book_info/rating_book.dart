import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learnova/features/navigation/books/book_detail/view/book_info_screen.dart';

class RatingBook extends StatelessWidget {
  const RatingBook({super.key, required this.widget});

  final BookInfoScreen widget;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (index) {
        double rating = widget.book.rating ?? 0.0;
        int fullStars = rating.floor();
        double fractionalPart = rating - fullStars;

        if (index < fullStars) {
          return Icon(Icons.star_rounded, color: Colors.amber, size: 32.sp);
        } else if (index == fullStars && fractionalPart > 0) {
          return Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.star_border_rounded, color: Colors.amber, size: 32.sp),

              ClipRect(
                clipper: _FractionalClipper(fraction: fractionalPart),
                child: Icon(
                  Icons.star_rounded,
                  color: Colors.amber,
                  size: 32.sp,
                ),
              ),
            ],
          );
        } else {
          return Icon(
            Icons.star_border_rounded,
            color: Colors.amber,
            size: 32.sp,
          );
        }
      }),
    );
  }
}

class _FractionalClipper extends CustomClipper<Rect> {
  final double fraction;

  _FractionalClipper({required this.fraction});

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(0, 0, size.width * fraction, size.height);
  }

  @override
  bool shouldReclip(CustomClipper<Rect> oldClipper) => true;
}
