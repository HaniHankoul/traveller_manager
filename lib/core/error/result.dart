import 'package:traveller_manager/core/error/failures.dart';

sealed class Result<T> {
  const Result();

  R fold<R>(
    R Function(Failure failure) onFailure,
    R Function(T data) onSuccess,
  ) {
    return switch (this) {
      FailureResult<T>(failure: final f) => onFailure(f),
      SuccessResult<T>(data: final d) => onSuccess(d),
    };
  }
}

final class SuccessResult<T> extends Result<T> {
  final T data;
  const SuccessResult(this.data);
}

final class FailureResult<T> extends Result<T> {
  final Failure failure;
  const FailureResult(this.failure);
}
