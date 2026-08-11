import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memoria/core/di/providers.dart';
import 'package:memoria/domain/entities/statistics_entity.dart';

final statisticsProvider = FutureProvider.autoDispose<StatisticsEntity>((ref) async {
  final result = await ref.watch(getStatisticsUseCaseProvider)();
  return result.fold((stats) => stats, (failure) => throw failure);
});
