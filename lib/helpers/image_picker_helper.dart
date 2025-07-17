import 'package:image_picker/image_picker.dart';

class ImagePickerHelper {
  final ImagePicker _picker = ImagePicker();

  static final ImagePickerHelper _instance = ImagePickerHelper._internal();

  factory ImagePickerHelper() {
    return _instance;
  }

  ImagePickerHelper._internal();

  Future<String?> pickImageFromCamera({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
  }) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        imageQuality: imageQuality,
      );

      return image?.path;
    } catch (e) {
      print('There was an error: $e');
      return null;
    }
  }

  Future<String?> pickImageFromGallery({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
  }) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        imageQuality: imageQuality,
      );

      return image?.path;
    } catch (e) {
      return null;
    }
  }
}
