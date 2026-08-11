import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memoria/core/di/providers.dart';
import 'package:memoria/domain/entities/index_status_entity.dart';

final indexStatusStreamProvider = StreamProvider<IndexStatusEntity>((ref) {
  return ref.watch(watchIndexStatusUseCaseProvider)();
});

/// Manual "run incremental index now" trigger (e.g. a pull-to-refresh or a
/// Settings → "Rebuild index" action), independent of the WorkManager
/// periodic schedule.
final runIncrementalIndexProvider = FutureProvider.autoDispose<void>((ref) async {
  await ref.watch(runIncrementalIndexUseCaseProvider)();
});
