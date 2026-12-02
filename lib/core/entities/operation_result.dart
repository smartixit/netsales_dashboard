class OperationResult<T> {
  const OperationResult({
    required this.message,
    this.data,
  });

  final String message;
  final T? data;
}
