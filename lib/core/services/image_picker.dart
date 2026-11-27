import 'package:image_picker/image_picker.dart' as img;

class MyImagePicker {
  final img.ImagePicker picker = img.ImagePicker();

  Future<String?> takePicture() async {
    final img.XFile? file = await picker.pickImage(
      source: img.ImageSource.camera,
    );

    if (file == null) return null;

    return file.path;
  }

  Future<String?> pickImage() async {
    final img.XFile? file = await picker.pickImage(
      source: img.ImageSource.gallery,
    );

    if (file == null) return null;

    return file.path;
  }
}
