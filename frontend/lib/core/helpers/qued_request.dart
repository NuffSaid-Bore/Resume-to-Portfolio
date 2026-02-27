import 'package:dio/dio.dart';

class QueuedRequest {
  final RequestOptions requestOptions;
  final ErrorInterceptorHandler handler;

  QueuedRequest(this.requestOptions, this.handler);
}
