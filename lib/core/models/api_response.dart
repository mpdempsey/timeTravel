/// Generic API response wrapper for consistent error handling
class ApiResponse<T> {
  final T? data;
  final String? error;
  final String? message;
  final bool isSuccess;
  
  const ApiResponse._({
    this.data,
    this.error,
    this.message,
    required this.isSuccess,
  });
  
  /// Create a successful response
  factory ApiResponse.success(T? data, {String? message}) {
    return ApiResponse._(
      data: data,
      message: message,
      isSuccess: true,
    );
  }
  
  /// Create an error response
  factory ApiResponse.error(String error) {
    return ApiResponse._(
      error: error,
      isSuccess: false,
    );
  }
  
  /// Check if the response has data
  bool get hasData => data != null;
  
  /// Check if the response has an error
  bool get hasError => error != null;
  
  /// Get data or throw if error
  T get dataOrThrow {
    if (isSuccess && data != null) {
      return data!;
    } else {
      throw Exception(error ?? 'Unknown error');
    }
  }
  
  /// Transform the data if successful
  ApiResponse<R> map<R>(R Function(T) transform) {
    if (isSuccess && data != null) {
      try {
        final transformedData = transform(data as T);
        return ApiResponse.success(transformedData);
      } catch (e) {
        return ApiResponse.error('Data transformation failed: ${e.toString()}');
      }
    } else {
      return ApiResponse.error(error ?? 'No data to transform');
    }
  }
  
  /// Handle the response with callbacks
  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(String error) onError,
  }) {
    if (isSuccess && data != null) {
      return onSuccess(data as T);
    } else {
      return onError(error ?? 'Unknown error');
    }
  }
  
  @override
  String toString() {
    if (isSuccess) {
      final messageStr = message != null ? ', message: $message' : '';
      return 'ApiResponse.success(data: $data$messageStr)';
    } else {
      return 'ApiResponse.error(error: $error)';
    }
  }
} 