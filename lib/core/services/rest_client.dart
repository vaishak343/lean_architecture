import 'package:dio/dio.dart';
import 'package:dartz/dartz.dart';
import '../errors/failure.dart';

abstract class RestClient {
  Future<Either<Failure, Response>> get(String path);
  Future<Either<Failure, Response>> post(String path, dynamic data);
  Future<Either<Failure, Response>> put(String path, dynamic data);
  Future<Either<Failure, Response>> delete(String path);
}

class DioRestClient implements RestClient {
  final Dio _dio;

  DioRestClient(this._dio);

  @override
  Future<Either<Failure, Response>> get(String path) async {
    try {
      final response = await _dio.get(path);
      return Right(response);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, Response>> post(String path, dynamic data) async {
    try {
      final response = await _dio.post(path, data: data);
      return Right(response);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, Response>> put(String path, dynamic data) async {
    try {
      final response = await _dio.put(path, data: data);
      return Right(response);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, Response>> delete(String path) async {
    try {
      final response = await _dio.delete(path);
      return Right(response);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  Failure _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const NetworkFailure('Connection timeout');
      case DioExceptionType.connectionError:
        return const NetworkFailure('No internet connection');
      case DioExceptionType.badResponse:
        return ServerFailure(
          'Server error: ${e.response?.statusMessage}',
          code: e.response?.statusCode,
        );
      default:
        return ServerFailure('Unknown error: ${e.message}');
    }
  }
}
