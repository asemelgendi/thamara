import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/widgets/custom_widgets/custom_button_widget.dart';
import '../../models/answers_model.dart';

class DiscussionWidget extends StatefulWidget {
  final DiscussionModel discussion;
  final VoidCallback onAddYours;

  const DiscussionWidget({
    super.key,
    required this.discussion,
    required this.onAddYours,
  });

  @override
  State<DiscussionWidget> createState() => _DiscussionWidgetState();
}

class _DiscussionWidgetState extends State<DiscussionWidget> {
  bool showAnswers = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.sideDrawerColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            spreadRadius: 2,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundImage: AssetImage(widget.discussion.userImage),
                radius: 20.r,
              ),
              SizedBox(width: 10.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.discussion.userName,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  //color: AppColors.bnvInactiveColor,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  widget.discussion.timeAgo,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.darkGreenColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            widget.discussion.question,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.blackColorText,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    showAnswers = !showAnswers;
                  });
                },
                child: Row(
                  children: [
                    Text(
                      'View Answers',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondaryColor,
                      ),
                    ),
                    Icon(
                      showAnswers
                          ? Icons.keyboard_arrow_down
                          : Icons.keyboard_arrow_right,
                      color: AppColors.primaryColor,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              CustomButtonWidget(
                onPressed: widget.onAddYours,
                text: 'Add Yours',
                width: 110.w,
                height: 35.h,
                borderRadius: 8.r,
                backgroundColor: AppColors.darkGreenColor,
                textSize: 14.sp,
                textColor: Colors.white,
              ),
            ],
          ),
          if (showAnswers && widget.discussion.answers != null)
            Padding(
              padding: EdgeInsets.only(top: 10.h),
              child: Column(
                children: widget.discussion.answers!.map((answer) {
                  return _buildAnswer(answer);
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAnswer(AnswerModel answer) {
    return Container(
      padding: EdgeInsets.all(15.w),
      margin: EdgeInsets.only(top: 8.h,bottom: 8.h,),

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        color: Colors.white,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundImage: AssetImage(answer.userImage),
            radius: 16.r,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  answer.userName,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryColor,
                  ),
                ),
                Text(
                  answer.timeAgo,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.bnvInactiveColor,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  answer.answer,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.blackColorText,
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
