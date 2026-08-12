import 'package:flutter/foundation.dart';

/// Entidad de dominio para una tarea. Dart puro, sin JSON — el campo `todo`
/// de la API se renombra a `title` en el mapper, no aquí.
@immutable
class Todo {
  const Todo({required this.id, required this.title, required this.completed});

  final int id;
  final String title;
  final bool completed;
}
