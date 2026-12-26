import 'package:file_picker/file_picker.dart';

/// A file the parent picked with the system picker (copied to a temporary
/// location by the picker).
class PickedFile {
  const PickedFile({required this.path, required this.name, required this.size});
  final String path;
  final String name;
  final int size;
}

/// System file picker, wrapped for tests. Uses the Storage Access Framework
/// on Android, so no storage permission is needed (DATA-02).
abstract interface class MediaPicker {
  Future<List<PickedFile>> pickVideos({bool allowMultiple = true});
  Future<PickedFile?> pickImage();

  /// Deletes the picker's temporary copies.
  Future<void> clearTemporaryFiles();
}

class FilePickerMediaPicker implements MediaPicker {
  const FilePickerMediaPicker();

  List<PickedFile> _map(FilePickerResult? r) => [
        for (final f in r?.files ?? const <PlatformFile>[])
          if (f.path != null) PickedFile(path: f.path!, name: f.name, size: f.size),
      ];

  @override
  Future<List<PickedFile>> pickVideos({bool allowMultiple = true}) async =>
      _map(await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: allowMultiple,
        withData: false,
      ));

  @override
  Future<PickedFile?> pickImage() async {
    final l = _map(await FilePicker.platform.pickFiles(
        type: FileType.image, allowMultiple: false, withData: false));
    return l.isEmpty ? null : l.first;
  }

  @override
  Future<void> clearTemporaryFiles() async {
    try {
      await FilePicker.platform.clearTemporaryFiles();
    } catch (_) {/* best effort */}
  }
}
