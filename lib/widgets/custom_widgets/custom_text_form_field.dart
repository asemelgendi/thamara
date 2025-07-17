import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomTextFormField extends StatefulWidget {
  final TextEditingController? controller;
  final String? initialValue;
  final String? hintText;
  final String? labelText;
  final Widget? prefixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool enabled;
  final String? Function(String?)? validator;
  final Function(String)? onChanged;
  final Function(String)? onFieldSubmitted;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final TextStyle? textStyle;
  final InputDecoration? decoration;
  final bool readOnly;
  final GestureTapCallback? onTap;
  final String? prefixIconImagePath;

  const CustomTextFormField({
    super.key,
    this.controller,
    this.initialValue,
    this.hintText,
    this.labelText,
    this.prefixIcon,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.enabled = true,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.textStyle,
    this.decoration,
    this.readOnly = false,
    this.onTap,
    this.prefixIconImagePath,
  });

  @override
  _CustomTextFormFieldState createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      initialValue: widget.initialValue,
      decoration: widget.decoration ??
          InputDecoration(
            hintText: widget.hintText,
            labelText: widget.labelText,
            hintStyle: GoogleFonts.roboto(
              fontSize: 13.sp,
              color: Colors.black.withOpacity(0.5),
              fontWeight: FontWeight.w400,
            ),
            labelStyle: GoogleFonts.roboto(
              fontSize: 13.sp,
              color: Colors.black,
              fontWeight: FontWeight.w400,
            ),
            prefixIcon: widget.prefixIconImagePath != null
                ? Padding(
                    padding: EdgeInsetsDirectional.only(start: 12.w, end: 10.w),
                    child: Image.asset(
                      widget.prefixIconImagePath!,
                      width: 18.w,
                      height: 16.w,
                    ),
                  )
                : widget.prefixIcon,
            prefixIconConstraints: BoxConstraints(
              minWidth: 24.w,
              minHeight: 16.w,
            ),
            contentPadding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            suffixIcon: widget.obscureText
                ? IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_off : Icons.visibility,
                      color: Colors.black.withOpacity(0.6),
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderSide: BorderSide(
                color: Colors.black.withOpacity(0.1),
              ),
              borderRadius: BorderRadius.circular(12.0),
            ),
            fillColor: Colors.white,
            filled: true,
          ),
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      obscureText: _obscureText,
      enabled: widget.enabled,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      style: widget.textStyle,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
    );
  }
}
