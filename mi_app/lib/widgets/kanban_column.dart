import 'package:flutter/material.dart';
import '../models/project_model.dart';
import 'task_card.dart';

class KanbanColumn extends StatelessWidget {
  final String title;
  final Color color;
  final List<Task> tasks;
  final Function(String taskId, TaskStatus newStatus) onTaskMoved;
  final Function(Task task) onTaskTap;
  final VoidCallback onAddTask;

  const KanbanColumn({
    super.key,
    required this.title,
    required this.color,
    required this.tasks,
    required this.onTaskMoved,
    required this.onTaskTap,
    required this.onAddTask,
  });

  @override
  Widget build(BuildContext context) {
    final status = TaskStatus.values.firstWhere(
      (s) => s.displayName == title,
      orElse: () => TaskStatus.pending,
    );

    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Column header
          _buildHeader(),
          
          // Tasks list with drag target
          Expanded(
            child: DragTarget<Task>(
              onWillAcceptWithDetails: (details) => details.data.status != status,
              onAcceptWithDetails: (details) {
                onTaskMoved(details.data.id, status);
              },
              builder: (context, candidateData, rejectedData) {
                return Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: candidateData.isNotEmpty 
                        ? color.withValues(alpha: 0.1)
                        : Colors.transparent,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                  ),
                  child: _buildTasksList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      child: Row(
        children: [
          // Status indicator
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          
          // Title
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ),
          
          // Task count
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              tasks.length.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          const SizedBox(width: 8),
          
          // Add task button
          InkWell(
            onTap: onAddTask,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.add,
                size: 20,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksList() {
    if (tasks.isEmpty) {
      return _buildEmptyColumn();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Draggable<Task>(
            data: task,
            feedback: Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 280,
                child: TaskCard(
                  task: task,
                  onTap: () {},
                  isDragging: true,
                ),
              ),
            ),
            childWhenDragging: Opacity(
              opacity: 0.5,
              child: TaskCard(
                task: task,
                onTap: () => onTaskTap(task),
              ),
            ),
            child: TaskCard(
              task: task,
              onTap: () => onTaskTap(task),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyColumn() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _getStatusIcon(),
            size: 48,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 12),
          Text(
            'No hay tareas',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Arrastra tareas aquí o\ncrea una nueva',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[400],
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onAddTask,
            icon: Icon(
              Icons.add,
              size: 16,
              color: color,
            ),
            label: Text(
              'Agregar',
              style: TextStyle(
                color: color,
                fontSize: 12,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: color),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon() {
    final status = TaskStatus.values.firstWhere(
      (s) => s.displayName == title,
      orElse: () => TaskStatus.pending,
    );

    switch (status) {
      case TaskStatus.pending:
        return Icons.pending_actions;
      case TaskStatus.inProgress:
        return Icons.work;
      case TaskStatus.completed:
        return Icons.check_circle;
      case TaskStatus.blocked:
        return Icons.block;
      default:
        return Icons.task;
    }
  }
}