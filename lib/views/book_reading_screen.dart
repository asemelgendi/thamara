import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:selectable/selectable.dart';
import 'package:share_plus/share_plus.dart';
import 'package:thamra/controllers/saved_controller.dart';
import 'package:thamra/controllers/settings_controller.dart';
//import 'package:thamra/controllers/settings_controller.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/services/book_storage_service.dart';

import '../controllers/book_reading_controller.dart';
import '../controllers/streak_controller.dart';
import '../utils/app_colors.dart';
import '../widgets/custom_widgets/custom_back_button.dart';

class Interval {
  int start;
  int end;
  Interval(this.start, this.end);
}

extension on List {
  List<Interval> mergeOverlapping() {
    if (isEmpty) return [];
    sort((a, b) => a.start.compareTo(b.start));
    final merged = <Interval>[];
    for (final interval in this) {
      if (merged.isEmpty) {
        merged.add(interval);
      } else {
        final last = merged.last;
        if (interval.start <= last.end + 1) {
          // Overlapping intervals: merge them.
          last.end = interval.end > last.end ? interval.end : last.end;
        } else {
          merged.add(interval);
        }
      }
    }
    return merged;
  }
}

// extension _IntervalMerge on List<_Interval> {
//   List<_Interval> mergeOverlapping() {
//     if (isEmpty) return this;
//     sort((a, b) => a.start.compareTo(b.start));
//     final merged = <_Interval>[];
//     for (final interval in this) {
//       if (merged.isEmpty) {
//         merged.add(interval);
//       } else {
//         final last = merged.last;
//         if (interval.start <= last.end + 1) {
//           // Overlapping intervals: merge them.
//           last.end = interval.end > last.end ? interval.end : last.end;
//         } else {
//           merged.add(interval);
//         }
//       }
//     }
//     return merged;
//   }
// }

class ReadingScreen extends StatefulWidget {
  final BooksModel book;
  final List<String> pages;
  final int? bundleId;
  final int? nextBookId;
  final bool isFromOffline;
  final int? currentPage;
  const ReadingScreen(
      {super.key,
      required this.book,
      required this.pages,
      required this.bundleId,
      this.isFromOffline = false,
      this.nextBookId,
      this.currentPage});

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  RxBool readingDarkMode = false.obs;
  final RxBool isSaved = false.obs;
  final BookStorageService bookStorageService = BookStorageService();
  late BookReadingController bookReadingController;
  final UserController userController = Get.find();
  final SavedController savedController = Get.isRegistered()
      ? Get.find()
      : Get.put(
          SavedController(),
        );

  final SettingsController settingsController =
      Get.isRegistered() ? Get.find() : Get.put(SettingsController());
  Timer? _timer;
  int _counter = 0;

  List<Interval> _getMergedHighlightsForPage(int pageNo, String text) {
    // Get.find<HomeController>().fetchContinueReading()
    List<Interval> intervals = [];
    // intervals.clear();
    // var intervals = <Interval>[];

    // final intervals = <Interval>[];

    // Get API highlights if available.
    print(
        '_____ Local intervals length ${bookReadingController.localIntervals.length}');

    print(
        'is opening this book first time ${!BookReadingController.hasLoadedHighlights(widget.book.id!)}');

    if (bookReadingController.localIntervals.isEmpty) {
      if (!BookReadingController.hasLoadedHighlights(widget.book.id!)) {
        intervals = bookReadingController.localIntervals;
        print('local intervals are empty');
        if (widget.book.highlightOverviews != null) {
          intervals.addAll(
            widget.book.highlightOverviews!
                .where((h) =>
                    h.pageNo == pageNo &&
                    h.startIndex != null &&
                    h.endIndex != null)
                .map((h) => Interval(h.startIndex!, h.endIndex!))
                .toList(),
          );
        }
        BookReadingController.markHighlightsAsLoaded(widget.book.id!);
        BookReadingController.setLocalIntervalCache(widget.book.id!, intervals);
      }
    } else {
      print('local intervals are not empty');
      intervals.clear();
      intervals.addAll(
        bookReadingController.localIntervals
            .map((h) => Interval(h.start, h.end))
            .toList(),
      );
      print('length of intervals from local');
      print(bookReadingController.localIntervals.length);
    }

    // Get local (unsynced) highlights.
    // intervals.addAll(
    //   bookReadingController.localHighlights
    //       .where((h) =>
    //           h.pageNo == pageNo && h.startIndex != null && h.endIndex != null)
    //       .map((h) => Interval(h.startIndex!, h.endIndex!))
    //       .toList(),
    // );
    // print('length of intervals local highlights');
    // print(bookReadingController.localHighlights.length);

    return intervals.mergeOverlapping();
  }

  /*TextSpan _buildHighlightedTextSpan(String text, List<Interval> intervals) {
    // Define the base style using GoogleFonts.cairo
    final baseStyle = GoogleFonts.cairo(
      fontSize: bookReadingController.textSize.value.sp,
      height: 1.5,
      color:
          bookReadingController.isDarkMode.value ? Colors.white : Colors.black,
    );

    final spans = <TextSpan>[];
    int currentIndex = 0;

    for (final interval in intervals) {
      // Add non-highlighted text before the interval.
      if (interval.start > currentIndex) {
        spans.add(TextSpan(
          text: text.substring(currentIndex, interval.start),
          style: baseStyle,
        ));
      }
      // Add highlighted text, merging baseStyle with the highlight background.
      spans.add(TextSpan(
        text: text.substring(interval.start, interval.end + 1),
        style: baseStyle.merge(
          TextStyle(backgroundColor: Colors.yellow.withOpacity(0.5)),
        ),
      ));
      currentIndex = interval.end + 1;
    }
    // Add any remaining text.
    if (currentIndex < text.length) {
      spans.add(TextSpan(
        text: text.substring(currentIndex),
        style: baseStyle,
      ));
    }

    return TextSpan(
      children: spans,
      style: baseStyle,
    );
  }*/

  TextSpan _buildHighlightedTextSpan(String text, List<Interval> intervals) {
    final baseStyle = GoogleFonts.cairo(
      fontSize: bookReadingController.textSize.value.sp,
      height: 1.5,
      color:
          bookReadingController.isDarkMode.value ? Colors.white : Colors.black,
    );

    final spans = <TextSpan>[];
    int currentIndex = 0;

    for (final interval in intervals) {
      // If the interval's start is beyond the text length, break out.
      if (interval.start >= text.length) break;

      // Clamp the interval's end to the maximum text index.
      final safeStart = interval.start;
      var safeEnd =
          interval.end >= text.length ? text.length - 1 : interval.end;

      // Debug print for clamping.
      if (interval.end >= text.length) {
        print(
            "Clamped interval end from ${interval.end} to $safeEnd for text length ${text.length}");
      }

      // Add non-highlighted text before the interval.
      if (safeStart > currentIndex) {
        spans.add(TextSpan(
          text: text.substring(currentIndex, safeStart),
          style: baseStyle,
        ));
      }
      // Add highlighted text.
      spans.add(TextSpan(
        text: text.substring(safeStart, safeEnd + 1),
        style: baseStyle.merge(
          TextStyle(backgroundColor: Colors.yellow.withOpacity(0.5)),
        ),
      ));
      currentIndex = safeEnd + 1;
    }
    // Add any remaining text.
    if (currentIndex < text.length) {
      spans.add(TextSpan(
        text: text.substring(currentIndex),
        style: baseStyle,
      ));
    }

    return TextSpan(
      children: spans,
      style: baseStyle,
    );
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _counter++;
    });
    print('This is the book id ${widget.book.id}');
    print('--------------------------------');
    print('CURRENT PAGE NUMBER: ${widget.currentPage}');
    print('IS CURRENT PAGE EMPTY ${widget.currentPage == null}');
    // print(
    // 'current page in controller $bookReadingController.currentPage.value');

    bookReadingController = Get.isRegistered()
        ? Get.find()
        : Get.put(BookReadingController(
            title: widget.book.title ?? '',
            content: widget.pages,
            pageNumber:
                widget.currentPage ?? 1, // changed the value from 1 to 0 here
            bookId: widget.book.id ?? 0,
          ));
    print(
        'current page in controller after adding the values ${bookReadingController.currentPage.value}');
    print('total pages in the book ${bookReadingController.pages.length}');
    pageController = PageController(
        initialPage: bookReadingController.currentPage.value - 1);
    final StreakController streakController =
        Get.isRegistered() ? Get.find() : Get.put(StreakController());
    print("Starting 3 minute API call");
    streakController.start3MinApiCall(bookId: widget.book.id!);
    Future.delayed(Duration.zero, () async {
      bool saved =
          await bookStorageService.isSoloBookSaved(widget.book.id ?? 0);
      isSaved.value = saved;
      if (widget.isFromOffline) {
        if (widget.pages.length == 1) {
          final res = await bookStorageService.updateBundleBookStatus(
              bundleId: widget.bundleId ?? 0,
              bookId: widget.book.id ?? 0,
              nextBookId: widget.nextBookId,
              newStatus: 'completed');
          if (res == 1) {
            savedController.fetchSavedBundles();
          } else {
            print('Error updating book status');
          }
        }
      }
//       else {
//         if (widget.pages.length == 1) {
//           bookReadingController.updateReadingStatus(
//               widget.bundleId ?? 0,
//               isCompleted: true,
//               widget.book.id ?? 0,
//               pageNumber: bookReadingController.currentPage.value);
//           print(
//               "1111111  The page number is ${bookReadingController.currentPage.value}");
//         }
// /*        if (widget.pages.length > 1) {
//           bookReadingController.updateReadingStatus(
//               widget.bundleId ?? 0, widget.book.id ?? 0,
//               pageNumber: bookReadingController.currentPage.value);
//         }*/
//         print(
//             "2222222  The page number is ${bookReadingController.currentPage.value}");
//         print('BOOOKKK ${bookReadingController.currentPage.value}');
//         print('BOOOKKK ${widget.book.id}');
//       }
    });
  }

  @override
  void dispose() {
    print("Cancelling timer");
    Get.find<StreakController>().cancelTimer();
    print('--------------------------------------');
    print('printing counter value');
    print(_counter);
    bookReadingController.sendReadingTime(
        userId: userController.user.value.id,
        bookId: widget.book.id ?? 0,
        counter: _counter);

    // print("_counter for reading time $_counter");

    super.dispose();
  }

  late PageController pageController = PageController();

  @override
  Widget build(BuildContext context) {
    print('This is the nextBookId: ${widget.nextBookId}');

    return WillPopScope(
      onWillPop: () async {
        return !EasyLoading.isShow;
      },
      child: Obx(
        () => Scaffold(
          backgroundColor: bookReadingController.isDarkMode.value
              ? const Color(0xFF525E30)
              : const Color(0xFFFFFCF3),
          body: Stack(
            children: [
              // Tab indicators
              Positioned(
                top: 50.h,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(bookReadingController.pages.length,
                      (index) {
                    return Obx(() {
                      bool isSelected =
                          bookReadingController.currentPage.value == index + 1;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            bookReadingController.currentPage.value = index + 1;
                            pageController.animateToPage(
                              index,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          },
                          child: Container(
                            height: 6.h,
                            width: 100.w,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (bookReadingController.isDarkMode.value
                                      ? const Color(0xFFB0A79C)
                                      : const Color(0xFF9E8C76))
                                  : (bookReadingController.isDarkMode.value
                                      ? const Color(0xFF1E1E1E)
                                      : const Color(0xFFE0D0BC)),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                        ),
                      );
                    });
                  }),
                ),
              ),

              // PageView for text pages
              Positioned(
                top: 140.h,
                left: 0,
                right: 0,
                bottom: 0,
                child: PageView.builder(
                  controller: pageController,
                  itemCount: bookReadingController.pages.length,
                  onPageChanged: (index) async {
                    bookReadingController.currentPage.value = index + 1;
                    if (widget.isFromOffline) {
                      if (bookReadingController.currentPage.value ==
                          bookReadingController.pages.length) {
                        final res =
                            await bookStorageService.updateBundleBookStatus(
                                bundleId: widget.bundleId ?? 0,
                                bookId: widget.book.id ?? 0,
                                nextBookId: widget.nextBookId,
                                newStatus: 'completed');
                        if (res == 1) {
                          savedController
                              .myBundles[savedController.myBundles.indexWhere(
                                  (bundle) =>
                                      bundle.id ==
                                      savedController
                                          .selectedOfflineBundle.value!.id)]
                              .booksList!
                              .firstWhere((book) => book.id == widget.book.id)
                              .status = 'completed';
                        } else {
                          print('Error updating book status');
                        }
                      }
                    } else {
                      bookReadingController.updateReadingStatus(
                          widget.bundleId ?? 0, widget.book.id ?? 0,
                          pageNumber: bookReadingController.currentPage.value);
                      //print('BOOOKKK ${bookReadingController.currentPage.value}');
                      print(
                          '--------------------------------------------------------- ');
                      print('page view builder body code running ');
                      print(
                          "3333333  The page number is ${bookReadingController.currentPage.value}");
                    }
                  },
                  itemBuilder: (context, index) {
                    return SingleChildScrollView(
                      padding: EdgeInsets.all(16.w),
                      child: Container(
                        // child: Selectable(
                        //   // selectWordOnLongPress: true,
                        //   // useExperimentalPopupMenu: true,
                        //   selectWordOnDoubleTap: true,
                        // popupMenuItems: [
                        //   // const SelectableMenuItem(
                        //   //   type: SelectableMenuItemType.copy,
                        //   // ),
                        //   SelectableMenuItem(
                        //     title: 'مشاركة',
                        //     isEnabled: (controller) =>
                        //         controller?.isTextSelected ?? false,
                        //     handler: (controller) {
                        //       final selectedText =
                        //           controller?.getSelection()?.text;
                        //       if (selectedText != null &&
                        //           selectedText.isNotEmpty) {
                        //         Share.share(selectedText);
                        //       }

                        //       controller?.deselectAll();
                        //       return true;
                        //     },
                        //   ),
                        //   SelectableMenuItem(
                        //     title: 'إزالة التمييز',
                        //     isEnabled: (controller) {
                        //       final selection = controller?.getSelection();
                        //       if (selection != null &&
                        //           selection.text != null &&
                        //           selection.text!.isNotEmpty) {
                        //         final selectedText = selection.text!;
                        //         // Get the full text of the current page.
                        //         final pageIndex =
                        //             bookReadingController.currentPage.value -
                        //                 1;
                        //         final fullPageText =
                        //             bookReadingController.pages[pageIndex];

                        //         final startIndex =
                        //             fullPageText.indexOf(selectedText);

                        //         final endIndex =
                        //             startIndex + selectedText.length - 1;

                        //         // print('Highlighted text: $selectedText');
                        //         // print('Start index: $startIndex');
                        //         // print('End index: $endIndex');

                        //         // final isHighlighted =
                        //         bookReadingController.highlightText.value =
                        //             bookReadingController.checkIfHighlighted(
                        //                 startIndex, endIndex);
                        //       }
                        //       return bookReadingController
                        //           .highlightText.value;
                        //     },
                        //     handler: (controller) {
                        //       final selection = controller?.getSelection();
                        //       if (selection != null &&
                        //           selection.text != null &&
                        //           selection.text!.isNotEmpty) {
                        //         final selectedText = selection.text!;
                        //         // Get the full text of the current page.
                        //         final pageIndex =
                        //             bookReadingController.currentPage.value -
                        //                 1;
                        //         final fullPageText =
                        //             bookReadingController.pages[pageIndex];

                        //         final startIndex =
                        //             fullPageText.indexOf(selectedText);

                        //         final endIndex =
                        //             startIndex + selectedText.length - 1;

                        //         print('Highlighted text: $selectedText');
                        //         print('Start index: $startIndex');
                        //         print('End index: $endIndex');

                        //         // final isHighlighted =
                        //         // bookReadingController.highlightText.value =
                        //         //     bookReadingController.checkIfHighlighted(
                        //         //         startIndex, endIndex);

                        //         // Now send these values to your highlight creation method.
                        //         bookReadingController.deleteHighlightOverview(
                        //           bookId: widget.book.id!,
                        //           summary: selectedText,
                        //           pageNo:
                        //               bookReadingController.currentPage.value,
                        //           startIndex: startIndex,
                        //           endIndex: endIndex,
                        //         );

                        //         controller?.deselectAll();
                        //       }
                        //       return true;
                        //     },
                        //   ),

                        //   SelectableMenuItem(
                        //     // title: 'أقتطف',
                        //     title: 'أقتطف',
                        //     // isEnabled: (controller) =>
                        //     //     controller?.isTextSelected ?? false,
                        //     isEnabled: (controller) {
                        //       final selection = controller?.getSelection();
                        //       if (selection != null &&
                        //           selection.text != null &&
                        //           selection.text!.isNotEmpty) {
                        //         final selectedText = selection.text!;
                        //         // Get the full text of the current page.
                        //         final pageIndex =
                        //             bookReadingController.currentPage.value -
                        //                 1;
                        //         final fullPageText =
                        //             bookReadingController.pages[pageIndex];

                        //         final startIndex =
                        //             fullPageText.indexOf(selectedText);

                        //         final endIndex =
                        //             startIndex + selectedText.length - 1;

                        //         // print('Highlighted text: $selectedText');
                        //         // print('Start index: $startIndex');
                        //         // print('End index: $endIndex');

                        //         // final isHighlighted =
                        //         bookReadingController.highlightText.value =
                        //             bookReadingController.checkIfHighlighted(
                        //                 startIndex, endIndex);
                        //       }
                        //       return !bookReadingController
                        //           .highlightText.value;
                        //     },
                        //     handler: (controller) {
                        //       final selection = controller?.getSelection();
                        //       if (selection != null &&
                        //           selection.text != null &&
                        //           selection.text!.isNotEmpty) {
                        //         final selectedText = selection.text!;
                        //         // Get the full text of the current page.
                        //         final pageIndex =
                        //             bookReadingController.currentPage.value -
                        //                 1;
                        //         final fullPageText =
                        //             bookReadingController.pages[pageIndex];

                        //         final startIndex =
                        //             fullPageText.indexOf(selectedText);

                        //         final endIndex =
                        //             startIndex + selectedText.length - 1;

                        //         print('Highlighted text: $selectedText');
                        //         print('Start index: $startIndex');
                        //         print('End index: $endIndex');

                        //         // final isHighlighted =
                        //         // bookReadingController.highlightText.value =
                        //         //     bookReadingController.checkIfHighlighted(
                        //         //         startIndex, endIndex);

                        //         bookReadingController
                        //             .createHighlightedOverview(
                        //           bookId: widget.book.id!,
                        //           summary: selectedText,
                        //           pageNo:
                        //               bookReadingController.currentPage.value,
                        //           startIndex: startIndex,
                        //           endIndex: endIndex,
                        //         );

                        //         controller?.deselectAll();
                        //       }

                        //       return true;
                        //     },
                        //   ),
                        //   // SelectableMenuItem(
                        //   //   title: 'Unhighlight',
                        //   //   isEnabled: (controller) =>
                        //   //       controller?.isTextSelected ?? false,
                        //   //   handler: (controller) {
                        //   //     final selection = controller?.getSelection();
                        //   //     if (selection != null &&
                        //   //         selection.text != null &&
                        //   //         selection.text!.isNotEmpty) {
                        //   //       final selectedText = selection.text!;
                        //   //       final pageIndex =
                        //   //           bookReadingController.currentPage.value -
                        //   //               1;
                        //   //       final fullPageText =
                        //   //           bookReadingController.pages[pageIndex];
                        //   //       final startIndex =
                        //   //           fullPageText.indexOf(selectedText);
                        //   //       final endIndex =
                        //   //           startIndex + selectedText.length - 1;

                        //   //       print('Highlighted text: $selectedText');
                        //   //       print('Start index: $startIndex');
                        //   //       print('End index: $endIndex');

                        //   //       bookReadingController.deleteHighlightOverview(
                        //   //         bookId: widget.book.id!,
                        //   //         summary: selectedText,
                        //   //         pageNo:
                        //   //             bookReadingController.currentPage.value,
                        //   //         startIndex: startIndex,
                        //   //         endIndex: endIndex,
                        //   //       );

                        //   //       controller?.deselectAll();
                        //   //     }
                        //   //     return true;
                        //   //   },
                        //   // ),
                        // ],
                        child: Obx(
                          () {
                            final pageText = bookReadingController.pages[index];
                            // Use (index + 1) as the page number.

                            // final mergedIntervals = _getMergedHighlightsForPage(
                            //     index + 1, pageText);
                            // // If there are any highlights, build a RichText with spans.
                            // if (mergedIntervals.isNotEmpty) {
                            //   return RichText(
                            //     text: _buildHighlightedTextSpan(
                            //         pageText, mergedIntervals),
                            //   );
                            // }
                            // Otherwise, just show plain text.

                            // return Text(
                            //   pageText,
                            //   style: TextStyle(
                            //     fontSize:
                            //         bookReadingController.textSize.value.sp,
                            //     height: 1.5,
                            //     color: bookReadingController.isDarkMode.value
                            //         ? Colors.white
                            //         : Colors.black,
                            //   ),
                            // );
                            return Html(
                              data: '<body>$pageText</body>',
                              style: {
                                "h1": Style(
                                    color:
                                        bookReadingController.isDarkMode.value
                                            ? Colors.white
                                            : Colors.black,
                                    fontSize: FontSize(bookReadingController
                                        .textSize.value.sp)),
                                "body": Style(
                                    // textAlign: TextAlign.right,
                                    // display: Display.block,
                                    color:
                                        bookReadingController.isDarkMode.value
                                            ? Colors.white
                                            : Colors.black,
                                    fontSize: FontSize(bookReadingController
                                        .textSize.value.sp)),
                                // ),
                                "p": Style(
                                    textAlign: TextAlign.right,
                                    display: Display.inlineBlock,
                                    color:
                                        bookReadingController.isDarkMode.value
                                            ? Colors.white
                                            : Colors.black,
                                    fontSize: FontSize(bookReadingController
                                        .textSize.value.sp)),
                                "li": Style(
                                    textAlign: TextAlign.right,
                                    color:
                                        bookReadingController.isDarkMode.value
                                            ? Colors.white
                                            : Colors.black,
                                    fontSize: FontSize(bookReadingController
                                        .textSize.value.sp)),
                                "ul": Style(
                                    textAlign: TextAlign.right,
                                    color:
                                        bookReadingController.isDarkMode.value
                                            ? Colors.white
                                            : Colors.black,
                                    fontSize: FontSize(bookReadingController
                                        .textSize.value.sp)),
                              },
                            );
                          },
                        ),
                      ),
                      // ),
                    );
                  },
                ),
              ),

              // Back Button
              Positioned(
                top: 55.h,
                right: 10.w,
                child: Obx(
                  () => CustomBackButton(
                    iconColor: bookReadingController.isDarkMode.value
                        ? Colors.white
                        : AppColors.lightBrownColor,
                    onPressed: () {
                      Get.back();
                    },
                  ),
                ),
              ),

              // Title
              Positioned(
                top: 70.h,
                left: 64.w,
                right: 64.w,
                child: Column(
                  children: [
                    Obx(() => Text(
                          bookReadingController.bookTitle.value,
                          style: TextStyle(
                            color: bookReadingController.isDarkMode.value
                                ? Colors.white
                                : Colors.black,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 5,
                        )),
                    SizedBox(height: 8.h),
                  ],
                ),
              ),

              // More Options Button
              Positioned(
                top: 70.h,
                left: 10.w,
                child: IconButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return Align(
                          alignment: Alignment.topRight,
                          child: Material(
                            color: Colors.transparent,
                            child: Container(
                              margin: EdgeInsets.only(top: 120.h, right: 16.w),
                              padding: EdgeInsets.all(16.w),
                              width: 250.w,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 6.r,
                                    offset: Offset(0, 4.r),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      /*  final themeController = Get.find<ThemeController>();
                                      themeController.toggleTheme();*/
                                      /*  final readingTheme = Get.find<ThemeController>(tag: "reading");
                                      readingTheme.toggleTheme();*/
                                      bookReadingController.toggleTheme();
                                    },
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.sunny,
                                          color: bookReadingController
                                                  .isDarkMode.value
                                              ? Color(0xFFA5B083)
                                              : Color(0xFF73815E),
                                        ),
                                        SizedBox(width: 8.w),
                                        Obx(() {
                                          return Text(
                                            //isDark
                                            bookReadingController
                                                    .isDarkMode.value
                                                ? "التبديل إلى الوضع الفاتح" // When dark, tap to switch to light.
                                                : "التبديل إلى الوضع الداكن",
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              color: bookReadingController
                                                      .isDarkMode.value
                                                  ? Colors.black
                                                  : Colors.black,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          );
                                        }),
                                      ],
                                    ),
                                  ),

                                  Divider(
                                    color: Colors.grey,
                                    thickness: 0.8.h,
                                    height: 24.h,
                                  ),
                                  // Row(
                                  //   children: [
                                  //     Icon(Icons.text_fields,
                                  //         color: AppColors.secondaryColor),
                                  //     SizedBox(width: 8.w),
                                  //     Text(
                                  //       "Text Size",
                                  //       style: TextStyle(
                                  //         fontSize: 16.sp,
                                  //         color: Colors.black,
                                  //         fontWeight: FontWeight.w500,
                                  //       ),
                                  //     ),
                                  //   ],
                                  // ),
                                  SizedBox(height: 16.h),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text("صغير",
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: bookReadingController
                                                    .isDarkMode.value
                                                ? Colors.black
                                                : Colors.black,
                                          )),
                                      Text("متوسط",
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: bookReadingController
                                                    .isDarkMode.value
                                                ? Colors.black
                                                : Colors.black,
                                          )),
                                      Text("كبير",
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: bookReadingController
                                                    .isDarkMode.value
                                                ? Colors.black
                                                : Colors.black,
                                          )),
                                      Text("ضخم",
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: bookReadingController
                                                    .isDarkMode.value
                                                ? Colors.black
                                                : Colors.black,
                                          )),
                                    ],
                                  ),
                                  Obx(() => Slider(
                                        value: bookReadingController
                                            .textSize.value,
                                        min: 12.0,
                                        max: 24.0,
                                        divisions: 3,
                                        activeColor: bookReadingController
                                                .isDarkMode.value
                                            ? Color(0xFFA5B083)
                                            : Color(0xFF73815E),
                                        inactiveColor: bookReadingController
                                                .isDarkMode.value
                                            ? Color(0xFFB0A79C)
                                            : Color(0xFF9E8C76),
                                        onChanged: (value) {
                                          bookReadingController.textSize.value =
                                              value;
                                        },
                                      )),
                                  Divider(
                                    color: Colors.grey,
                                    thickness: 0.8.h,
                                    height: 32.h,
                                  ),
                                  GestureDetector(
                                    onTap: () async {
                                      if (isSaved.value) {
                                        await bookStorageService
                                            .unsaveSoloBook(widget.book.id!);
                                        isSaved.value = false;
                                        Navigator.pop(context);
                                        // Removed Book - This book has been removed from the Saved List
                                        Get.snackbar(
                                          "تمت الإزالة",
                                          "تمت إزالة هذا الكتاب من قائمة الكتب المحفوظة",
                                          snackPosition: SnackPosition.TOP,
                                          backgroundColor: bookReadingController
                                                  .isDarkMode.value
                                              ? Color(0xFFA5B083)
                                              : Color(0xFF73815E),
                                          colorText: Colors.white,
                                        );
                                        Get.find<SavedController>()
                                                .savedBooks
                                                .value =
                                            await bookStorageService
                                                .getSoloSavedBooks();
                                        return;
                                      }
                                      final int res = await bookStorageService
                                          .saveSoloBook(widget.book);
                                      isSaved.value = true;
                                      Navigator.pop(context);
                                      // Saved - Book saved to read offline!
                                      Get.snackbar(
                                        "تم الحفظ",
                                        "تم حفظ الكتاب للقراءة دون اتصال",
                                        snackPosition: SnackPosition.TOP,
                                        backgroundColor: bookReadingController
                                                .isDarkMode.value
                                            ? Color(0xFFA5B083)
                                            : Color(0xFF73815E),
                                        colorText: Colors.white,
                                      );
                                      Get.find<SavedController>()
                                              .savedBooks
                                              .value =
                                          await bookStorageService
                                              .getSoloSavedBooks();
                                    },
                                    child: Row(
                                      children: [
                                        Obx(
                                          () => Icon(
                                            isSaved.value
                                                ? Icons.bookmark_added
                                                : Icons.bookmark_border,
                                            color: bookReadingController
                                                    .isDarkMode.value
                                                ? Color(0xFFA5B083)
                                                : Color(0xFF73815E),
                                          ),
                                        ),
                                        SizedBox(width: 8.w),
                                        Obx(
                                          () => Text(
                                            isSaved.value
                                                ? "محفوظ بالفعل"
                                                : "حفظ للقراءة دون اتصال",
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              color: Colors.black,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  icon: Icon(Icons.more_vert,
                      color: bookReadingController.isDarkMode.value
                          ? Color(0xFF3E3E3E)
                          : Color(0xFFC9AA94),
                      size: 30.h),
                ),
              ),

              // Current Page Indicator
              Positioned(
                top: 120.h,
                right: 16.w,
                child: Obx(() => Text(
                      "Page ${bookReadingController.currentPage.value}",
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: bookReadingController.isDarkMode.value
                            ? Colors.white
                            : Colors.black,
                        fontWeight: FontWeight.w400,
                      ),
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
