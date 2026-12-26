import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_database.dart';
import 'daos/video_dao.dart';
import 'daos/category_dao.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

final videoDaoProvider = Provider<VideoDao>((ref) {
  final db = ref.watch(databaseProvider);
  return db.videoDao;
});

final categoryDaoProvider = Provider<CategoryDao>((ref) {
  final db = ref.watch(databaseProvider);
  return db.categoryDao;
});

