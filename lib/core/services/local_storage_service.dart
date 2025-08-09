import 'package:shared_preferences/shared_preferences.dart';
import 'package:dartz/dartz.dart';
import '../errors/failure.dart';

abstract class LocalStorageService {
  Future<Either<Failure, String?>> getString(String key);
  Future<Either<Failure, bool>> setString(String key, String value);
  Future<Either<Failure, bool>> remove(String key);
}

class SharedPrefsService implements LocalStorageService {
  final SharedPreferences _prefs;

  SharedPrefsService(this._prefs);

  @override
  Future<Either<Failure, String?>> getString(String key) async {
    try {
      final result = _prefs.getString(key);
      return Right(result);
    } catch (e) {
      return Left(CacheFailure('Failed to get data: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> setString(String key, String value) async {
    try {
      final result = await _prefs.setString(key, value);
      return Right(result);
    } catch (e) {
      return Left(CacheFailure('Failed to save data: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> remove(String key) async {
    try {
      final result = await _prefs.remove(key);
      return Right(result);
    } catch (e) {
      return Left(CacheFailure('Failed to remove data: $e'));
    }
  }
}
