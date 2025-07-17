import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/models/book_category_model.dart';

class GenrePopup extends StatelessWidget {
  final List<BookCategoryModel> genres;
  final Function(int) onGenreSelected;
  final Offset position;

  const GenrePopup({
    super.key,
    required this.genres,
    required this.onGenreSelected,
    required this.position,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: position.dx,
          top: position.dy,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 200.w,
              decoration: BoxDecoration(
                color: const Color(0xFFF8EDE3),
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8.r,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: EdgeInsets.all(12.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Search By Genre:',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.brown,
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  if (genres.isEmpty)
                    Text(
                      "No category found",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.red, // You can change the color as needed
                      ),
                    )
                  else
                    ...genres.map(
                      (genre) => Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              print("the genre in functio is here:${genre}");
                              if (onGenreSelected != null) {
                                // Example: Convert genre to categoryId
                                onGenreSelected!(genre.id ?? 0);
                              }
                              Get.back();
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.h),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    genre.categoryName ?? '',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: Colors.black,
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    size: 14.sp,
                                    color: Colors.brown,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Divider(color: Colors.brown.withOpacity(0.3)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// void showGenrePopup(BuildContext context, List<String> genres,
//     Function(String) onGenreSelected, Offset position) {
//   showDialog(
//     context: context,
//     builder: (context) => GenrePopup(
//       genres: genres,
//       onGenreSelected: onGenreSelected,
//       position: position,
//     ),
//   );
// }
