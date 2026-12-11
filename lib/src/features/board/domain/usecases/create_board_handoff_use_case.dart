import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/board_handoff.dart';
import '../repositories/board_repository.dart';

class CreateBoardHandoffUseCase {
  final BoardRepository _repository;

  CreateBoardHandoffUseCase(this._repository);

  Future<Either<Failure, BoardHandoff>> call({CancelToken? cancelToken}) {
    return _repository.createBoardHandoff(cancelToken: cancelToken);
  }
}
