import 'package:image_picker/image_picker.dart';

class ImagePickerServices {
  final ImagePicker _imagePicker = ImagePicker();

  bool _isPicking = false;

  Future<List<XFile>> pickImages() async {
    if (_isPicking) {
      return [];
    }

    _isPicking = true;

    try {
      return await _imagePicker.pickMultiImage();
    } finally {
      _isPicking = false;
    }
  }

  Future<XFile?> pickImage() async {
    if (_isPicking) {
      return null;
    }

    _isPicking = true;

    try {
      return await _imagePicker.pickImage(source: ImageSource.gallery);
    } finally {
      _isPicking = false;
    }
  }
}
