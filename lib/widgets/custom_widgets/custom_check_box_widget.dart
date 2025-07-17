import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thamra/utils/app_colors.dart';

class CustomCheckBoxWidget extends StatefulWidget {
  final bool isSelected;
  final VoidCallback? onTap;

  const CustomCheckBoxWidget({
    super.key,
    required this.isSelected,
    this.onTap,
  });

  @override
  _SelectableWidgetState createState() => _SelectableWidgetState();
}

class _SelectableWidgetState extends State<CustomCheckBoxWidget> {
  bool _selected = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.isSelected;
  }

  void _handleTap() {
    setState(() {
      _selected = !_selected;
    });

    if (widget.onTap != null) {
      widget.onTap!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: _selected ? AppColors.darkGreenColor : Colors.grey,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: _selected ? AppColors.darkGreenColor : Colors.grey.shade400,
            width: 2,
          ),
        ),
        child: Center(
          child: _selected
              ? Icon(Icons.check_circle,
                  color: AppColors.whiteColor, size: 40.r)
              : Icon(Icons.circle_outlined,
                  color: AppColors.whiteColor, size: 40.r),
        ),
      ),
    );
  }
}
