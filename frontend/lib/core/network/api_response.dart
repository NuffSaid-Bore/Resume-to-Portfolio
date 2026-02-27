class ApiResult<T> {
  final bool success;
  final String message;
  final T? data;

  ApiResult.success(this.data, {this.message = "Success"}) : success = true;
  ApiResult.failure(this.message) : success = false, data = null;
}
