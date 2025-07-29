// AUDIO FEATURE REMOVED - Audio player screen commented out
// This screen provides a full audio player interface with:
// - Play/pause controls
// - Progress slider
// - Seek forward/backward buttons
// - Playback speed controls
// - Book cover display

/*
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/audio_controller.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/widgets/custom_widgets/custom_back_button.dart';

// import '../../controllers/audio_pop_controller.dart';
import '../../widgets/other/audio_player_popup.dart';

class AudioPlayerScreen extends StatefulWidget {
  final BooksModel book;
  const AudioPlayerScreen({super.key, required this.book});

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  final AudioController controller = Get.isRegistered()
      ? Get.find<AudioController>()
      : Get.put(AudioController());
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    controller.togglePlayPause(widget.book);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    controller.downloadedAudioFile = null;
    controller.audioPlayer.pause();
    EasyLoading.dismiss();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      body: Stack(
        children: [
          Container(
            height: ScreenUtil().screenHeight * 0.55,
            color: AppColors.containerColor.withOpacity(0.4),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(right: 10.w, top: 10.h, left: 10.w),
                  child: CustomBackButton(
                    onPressed: () {
                      controller.isOpen.value = true;
                      controller.currentBook.value = widget.book;
                      Get.back();
                    },
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: SizedBox(
                            height: ScreenUtil().screenHeight * 0.39,
                            child: Image.network(
                              fit: BoxFit.cover,
                              widget.book.image != null &&
                                      widget.book.image!.isNotEmpty
                                  ? widget.book.image!
                                  : 'https://plus.unsplash.com/premium_photo-1669652639337-c513cc42ead6?q=80&w=1974&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
                            ),
                          ),
                        ),
                        SizedBox(height: 9.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              SizedBox(height: 40.h),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      widget.book.title ?? "No Title",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 18.sp,
                                        color: AppColors.themeColor1,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 20.w),
                                  //Image.asset(AppImages.saveIcon, width: 30.w),
                                  GestureDetector(
                                    ///
                                    ///
                                    onTap: () {
                                      showPlaybackPopup(Get.isRegistered()
                                          ? Get.find<AudioController>()
                                          : Get.put(AudioController()));
                                    },
                                    child: Icon(
                                      Icons.more_vert,
                                      color: AppColors.darkGreenColor,
                                      size: 30.r,
                                    ),
                                  )
                                ],
                              ),
                              SizedBox(height: 20.h),
                              Text(
                                widget.book.author ?? "No Author",
                                style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 16.sp,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                              SizedBox(height: 30.h),
                              Obx(
                                () => Column(
                                  children: [
                                    SliderTheme(
                                      data: SliderThemeData(
                                        trackHeight: 4.h,
                                        thumbShape: RoundSliderThumbShape(
                                          enabledThumbRadius: 6.r,
                                        ),
                                        overlayShape: RoundSliderOverlayShape(
                                          overlayRadius: 14.r,
                                        ),
                                        activeTrackColor:
                                            AppColors.primaryColor,
                                        inactiveTrackColor: AppColors.greyColor
                                            .withOpacity(0.3),
                                        thumbColor: AppColors.primaryColor,
                                        overlayColor: AppColors.primaryColor
                                            .withOpacity(0.2),
                                      ),
                                      child: Slider(
                                        value: controller.progress.value,
                                        onChanged: (value) =>
                                            controller.updateProgress(value),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 20.w),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            controller.currentTime.value,
                                            style: TextStyle(
                                              color: AppColors.blackColor,
                                              fontSize: 12.sp,
                                            ),
                                          ),
                                          Text(
                                            controller.totalTime.value,
                                            style: TextStyle(
                                              color: AppColors.blackColor,
                                              fontSize: 12.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 30.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Center(
                                    child: GestureDetector(
                                      onTap: controller.seekBackward,
                                      child: Image.asset(
                                        AppImages.back5,
                                        width: 40.r,
                                        height: 40.r,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 50.w),
                                  Obx(
                                    () => GestureDetector(
                                      onTap: () {
                                        controller.togglePlayPause(widget.book);
                                      },
                                      child: Image.asset(
                                        controller.isPlaying.value
                                            ? AppImages.pauseIcon
                                            : AppImages.playIcon,
                                        width: 60.r,
                                        height: 60.r,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 50.w),
                                  GestureDetector(
                                    onTap: controller.seekForward,
                                    child: Image.asset(
                                      AppImages.forward5,
                                      width: 40.r,
                                      height: 40.r,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 32.w),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
*/
