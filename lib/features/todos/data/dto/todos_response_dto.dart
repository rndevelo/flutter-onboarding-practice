import 'package:flutter_template/features/todos/data/dto/todo_dto.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'todos_response_dto.freezed.dart';
part 'todos_response_dto.g.dart';

/// Formato de transporte del sobre paginado de `/todos`
/// (`{ todos: [...], total, skip, limit }`).
@freezed
abstract class TodosResponseDto with _$TodosResponseDto {
  const factory TodosResponseDto({
    @Default(<TodoDto>[]) final List<TodoDto> todos,
    final int? total,
    final int? skip,
    final int? limit,
  }) = _TodosResponseDto;

  factory TodosResponseDto.fromJson(final Map<String, dynamic> json) => _$TodosResponseDtoFromJson(json);
}
