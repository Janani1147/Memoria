import 'package:memoria/core/utils/result.dart';
import 'package:memoria/domain/entities/statistics_entity.dart';
import 'package:memoria/domain/repositories/statistics_repository.dart';

class GetStatisticsUseCase {
  const GetStatisticsUseCase(this._repository);

  final StatisticsRepository _repository;

  Future<Result<StatisticsEntity>> call() => _repository.getStatistics();
}
