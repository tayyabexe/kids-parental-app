import 'dart:async';
import 'dart:io';

import 'package:kids_cartoon_hub/core/services/impl/download_engine.dart';
import 'package:kids_cartoon_hub/core/services/impl/media_picker.dart';

class FakeEngine implements DownloadEngine {
  final List<EngineTask> enqueued = [];
  final List<String> paused = [], resumed = [], cancelled = [];
  bool enqueueOk = true;
  bool resumeOk = true;
  final StreamController<EngineUpdate> _c = StreamController.broadcast();

  void emit(EngineUpdate u) => _c.add(u);

  /// Writes [bytes] to the task's file and reports completion.
  Future<void> complete(EngineTask t, List<int> bytes) async {
    await File(t.filePath).writeAsBytes(bytes);
    emit(EngineProgressUpdate(t.taskId, 1.0, expectedBytes: bytes.length));
    emit(EngineStatusUpdate(t.taskId, EngineStatus.complete));
  }

  @override
  Stream<EngineUpdate> get updates => _c.stream;
  @override
  Future<void> initialize() async {}
  @override
  Future<bool> enqueue(EngineTask task) async {
    enqueued.add(task);
    return enqueueOk;
  }

  @override
  Future<bool> pause(String taskId) async {
    paused.add(taskId);
    return true;
  }

  @override
  Future<bool> resume(String taskId) async {
    resumed.add(taskId);
    return resumeOk;
  }

  @override
  Future<bool> cancel(String taskId) async {
    cancelled.add(taskId);
    return true;
  }

  @override
  Future<bool> ensureNotificationPermission() async => true;
}

class FakePicker implements MediaPicker {
  List<PickedFile> videos = [];
  PickedFile? image;
  int clears = 0;
  @override
  Future<List<PickedFile>> pickVideos({bool allowMultiple = true}) async => videos;
  @override
  Future<PickedFile?> pickImage() async => image;
  @override
  Future<void> clearTemporaryFiles() async => clears++;
}
