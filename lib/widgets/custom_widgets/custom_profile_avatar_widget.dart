import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:thamra/utils/enums.dart';

class ProfileAvatar extends StatelessWidget {
  final double size;
  final String imagePath;
  final ImageType imageType;
  final String? errorImagePath;
  final Color backgroundColor;
  final VoidCallback? onCameraPressed;

  const ProfileAvatar({
    super.key,
    this.size = 100.0,
    required this.imagePath,
    required this.imageType,
    this.errorImagePath = 'assets/images/error-image.png',
    this.backgroundColor = const Color(0xFF34495E),
    this.onCameraPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Main avatar container
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
          ),
          child: ClipOval(
            child: _buildImage(),
          ),
        ),

        // Camera icon
        if (onCameraPressed != null)
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: onCameraPressed,
              child: Container(
                padding: EdgeInsets.all(size * 0.08),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.camera_alt,
                  size: size * 0.2,
                  color: backgroundColor,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildImage() {
    switch (imageType) {
      case ImageType.asset:
        return Image.asset(
          imagePath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildErrorImage();
          },
        );
      case ImageType.file:
        return Image.file(
          File(imagePath),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildErrorImage();
          },
        );

      case ImageType.network:
        return CachedNetworkImage(
          imageUrl: imagePath,
          fit: BoxFit.cover,
          placeholder: (context, url) => const Center(
            child: CircularProgressIndicator(),
          ),
          errorWidget: (context, url, error) {
            return _buildErrorImage();
          },
        );
    }
  }

  Widget _buildErrorImage() {
    if (errorImagePath != null) {
      return Image.asset(
        errorImagePath!,
        fit: BoxFit.cover,
      );
    }
    return Container(
        color: backgroundColor,
        child: Icon(
          Icons.error_outline,
          size: size * 0.5,
          color: Colors.white54,
        ));
  }
}
