import 'package:memoria/core/utils/result.dart';
import 'package:memoria/domain/entities/statistics_entity.dart';

abstract interface class StatisticsRepository {
  Future<Result<StatisticsEntity>> getStatistics();
}
