import 'package:freezed_annotation/freezed_annotation.dart';

part 'todo_dto.freezed.dart';
part 'todo_dto.g.dart';

/// Formato de transporte de una tarea — refleja tal cual el nombre de campo `todo`
/// de DummyJSON (no `title`); el mapper lo renombra al construir la entidad.
@freezed
abstract class TodoDto with _$TodoDto {
  const factory TodoDto({
    required final int id,
    required final String todo,
    required final bool completed,
    final int? userId,
  }) = _TodoDto;

  factory TodoDto.fromJson(final Map<String, dynamic> json) => _$TodoDtoFromJson(json);
}
