import 'package:memoria/core/error/failures.dart';

/// Minimal Either-style result type used at every repository/use-case
/// boundary instead of throwing across layers. Keeps the dependency graph
/// free of a third-party functional-programming package for one type.
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok<T>;
  const factory Result.err(Failure failure) = Err<T>;

  bool get isOk => this is Ok<T>;
  bool get isErr => this is Err<T>;

  R fold<R>(R Function(T value) onOk, R Function(Failure failure) onErr) {
    final self = this;
    if (self is Ok<T>) return onOk(self.value);
    if (self is Err<T>) return onErr(self.failure);
    throw StateError('Unreachable');
  }

  T? get valueOrNull => switch (this) {
        Ok<T>(value: final v) => v,
        Err<T>() => null,
      };

  Failure? get failureOrNull => switch (this) {
        Ok<T>() => null,
        Err<T>(failure: final f) => f,
      };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
