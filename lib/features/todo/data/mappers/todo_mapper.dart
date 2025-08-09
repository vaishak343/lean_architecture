import '../models/todo_model.dart';
import '../../logic/todo.dart';

class TodoMapper {
  Todo toEntity(TodoModel model) {
    return Todo(
      id: model.id,
      title: model.title,
      description: model.description,
      isCompleted: model.isCompleted,
      createdAt: DateTime.parse(model.createdAt),
      updatedAt:
          model.updatedAt != null ? DateTime.parse(model.updatedAt!) : null,
    );
  }

  TodoModel toModel(Todo entity) {
    return TodoModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      isCompleted: entity.isCompleted,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt?.toIso8601String(),
    );
  }

  List<Todo> toEntityList(List<TodoModel> models) {
    return models.map(toEntity).toList();
  }

  List<TodoModel> toModelList(List<Todo> entities) {
    return entities.map(toModel).toList();
  }
}
