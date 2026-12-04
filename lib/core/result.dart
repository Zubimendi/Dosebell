sealed class Result<T, E> {
  const Result();

  R when<R>({
    required R Function(T value) ok,
    required R Function(E error) err,
  }) {
    final self = this;
    return switch (self) {
      Ok(:final value) => ok(value),
      Err(:final error) => err(error),
    };
  }
}

final class Ok<T, E> extends Result<T, E> {
  const Ok(this.value);

  final T value;
}

final class Err<T, E> extends Result<T, E> {
  const Err(this.error);

  final E error;
}
