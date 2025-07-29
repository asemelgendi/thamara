// AUDIO FEATURE REMOVED - Voice selection screen commented out
// This screen allows users to select different voice options for text-to-speech
// Contains voice selection UI and audio controller integration

/*
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/audio_controller.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/views/Home/audio_player_Screen.dart';
import 'package:thamra/widgets/custom_widgets/custom_audio_selectble_widget.dart';
import 'package:thamra/widgets/custom_widgets/custom_back_button.dart';
import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';

class VoiceSelectionScreen extends StatelessWidget {
  final BooksModel book;

  VoiceSelectionScreen({super.key, required this.book});

  final AudioController controller = Get.isRegistered<AudioController>()
      ? Get.find<AudioController>()
      : Get.put(AudioController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomBackButton(
                  onPressed: () {
                    Get.back();
                    controller.stopAudio();  // <-- Stop audio when navigating back
                  },
                ),
                SizedBox(height: 20.h),
                Center(
                  child: Container(
                    width: 200.w,
                    height: 200.h,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: AssetImage(AppImages.streak_background),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Center(
                      child: Image.asset(
                        AppImages.audioImage,
                        width: 60.w,
                        height: 60.h,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 30.h),
                Center(
                  child: Text(
                    "select_voice_option".tr,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 18.sp,
                      color: AppColors.primaryColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 25.h),
                GetBuilder<AudioController>(
                  builder: (controller) => ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.audioData.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 5.h),
                        child: CustomAudioSelectableWidget(
                          onTap: () async {
                            controller.onTap(index);
                         // await Future.delayed(Duration(milliseconds: 300));
                            controller.downloadAndPlayTTS(
                              book.content ?? 'No Content',
                              book.title ?? "No Title",
                            );  // <-- Play the selected voice
                          },
                          leading: Image.asset(
                            AppImages.volumeIcon,
                            height: 20.h,
                            width: 20.w,
                          ),
                          isSelected: controller.selectedIndex.value == index,
                          title: controller.audioData[index],
                          height: 60.h,
                          trailing: controller.selectedIndex.value == index
                              ? Image.asset(
                            AppImages.checkboxIcon,
                            height: 20.h,
                            width: 20.w,
                          )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 20.h),
                CustomButtonWidget(
                  text: "continue_listening".tr,
                  onPressed: () {
                    Get.to(() => AudioPlayerScreen(
                      book: book,
                    ));
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
*/
