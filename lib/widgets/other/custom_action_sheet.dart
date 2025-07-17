import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomActionSheet extends StatelessWidget {
  final List<SheetAction> actions;
  final VoidCallback? onClose;

  const CustomActionSheet({
    super.key,
    required this.actions,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Grid of actions
          SizedBox(
            height: ((actions.length / 2).ceil() * 80)
                .h, // Calculate height based on number of rows needed
            child: GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              childAspectRatio:
                  2, // Adjust this value to control item height/width ratio
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10.h, // Add vertical spacing between items
              crossAxisSpacing: 10.w, // Add horizontal spacing between items
              children: actions
                  .map((action) => _buildActionItem(action, context))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(SheetAction action, BuildContext context) {
    return InkWell(
      onTap: () {
        if (action.onTap != null) {
          action.onTap!();
          Navigator.of(context).pop();
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Image.asset(
              action.iconPath,
              height: 40.r,
              width: 40.r,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            action.label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class SheetAction {
  final String iconPath;
  final String label;

  final VoidCallback? onTap;

  SheetAction({
    required this.iconPath,
    required this.label,
    this.onTap,
  });
}
