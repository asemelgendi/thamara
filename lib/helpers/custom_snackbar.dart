import 'package:flutter/material.dart';


class CustomSnackBar {
  static void showDragHint(BuildContext context) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.drag_handle, color: Colors.white),
            SizedBox(width: 8),
            Text(
        "اسحب العناصر لأعلى أو لأسفل لإعادة ترتيبها"       ,
              style: TextStyle(fontFamily: 'Cairo'),
            ),
          ],
        ),
        backgroundColor: Color(0xFF7D913A),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: EdgeInsets.all(16),
      ),
    );
  }
}