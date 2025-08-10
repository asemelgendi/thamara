import 'dart:developer';

import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../controllers/user_controller.dart';
import '../views/task_management/data/dtos/routine_dto.dart';
import '../views/task_management/data/dtos/task_dto.dart';

class ApiClient {
  final Dio dio;

  ApiClient(this.dio);
  final UserController userController = Get.find();
  Future<List<TaskDto>> getTasks() async {
    log("here tokenauth ${userController.token}");
    try {
      final response = await dio.get(
        '/api/v2/todos/user/todo-logs',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
          headers: {
            'Authorization': 'Bearer ${userController.token}',
            'Content-Type': 'application/json',
          },),
      );

      if (response.statusCode == 200) {
        return (response.data as List)
            .map((e) => TaskDto.fromJson(e))
            .toList();
      } else if (response.statusCode == 404) {
        return []; // Return empty list for 404
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Failed to load tasks with status ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Connection timeout. Please check your internet connection.');
      }
      rethrow;
    }
  }

  Future<List<RoutineDto>> getRoutines() async {
    try {
      final response = await dio.get(
        '/routines',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200) {
        return (response.data as List)
            .map((e) => RoutineDto.fromJson(e))
            .toList();
      } else if (response.statusCode == 404) {
        return []; // Return empty list for 404
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Failed to load routines with status ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Connection timeout. Please check your internet connection.');
      }
      rethrow;
    }
  }


  Future<void> updateTask(int id, Map<String, dynamic> data) async {
    const String tag = 'TaskAPI';
    try {
      developer.log('Starting task update',
          name: tag,
          time: DateTime.now(),
          error: {'id': id, 'data': data}
      );

      // Prepare the request body according to API specs
      final requestBody = <String, dynamic>{};

      // Handle status
      if (data.containsKey('status')) {
        final status = data['status']?.toString().toLowerCase();
        if (status == 'pending' || status == 'completed') {
          requestBody['status'] = status;
        } else {
          throw ArgumentError('Invalid status value. Must be "pending" or "completed"');
        }
      }

      // Handle date
      if (data.containsKey('due_date') || data.containsKey('date')) {
        final dateValue = data['due_date'] ?? data['date'];
        if (dateValue != null) {
          try {
            final date = dateValue is DateTime ? dateValue : DateTime.parse(dateValue.toString());
            requestBody['date'] = date.toIso8601String().split('T')[0];
          } catch (e) {
            throw ArgumentError('Invalid date format. Expected YYYY-MM-DD');
          }
        }
      }

      // Handle reminder - special case for your API
      if (data.containsKey('reminder')) {
        final reminder = data['reminder'];
        if (reminder is bool) {
          requestBody['reminder'] = reminder ? 1 : 0;
        } else if (reminder is int && (reminder == 0 || reminder == 1)) {
          requestBody['reminder'] = reminder;
        } else {
          throw ArgumentError('Invalid reminder value. Must be boolean or 0/1');
        }

        // Special handling for your API requirement
        if (requestBody['reminder'] == 0) {
          requestBody['reminderTime'] = '12:00'; // Default time when reminder is off
        }
      }

      // Handle reminderTime for when reminder is enabled
      if (data.containsKey('reminderTime') && (requestBody['reminder'] ?? 0) == 1) {
        final timeValue = data['reminderTime']?.toString();
        if (timeValue != null && timeValue.isNotEmpty) {
          if (!RegExp(r'^([01]?[0-9]|2[0-3]):[0-5][0-9]$').hasMatch(timeValue)) {
            throw ArgumentError('Invalid time format. Expected HH:mm');
          }
          requestBody['reminderTime'] = timeValue;
        }
      }

      developer.log('Final request payload',
          name: tag,
          error: requestBody
      );

      final response = await dio.patch(
        '/api/v2/todos/user/todo-logs/$id',
        data: requestBody,
        options: Options(
          headers: {
            'Authorization': 'Bearer ${userController.token}',
            'Content-Type': 'application/json',
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      developer.log('API Response',
          name: tag,
          error: {
            'status': response.statusCode,
            'data': response.data
          }
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        final errorMsg = response.data['error'] ?? 'Failed to update task';
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: errorMsg,
        );
      }
    } on DioException catch (e) {
      developer.log('API Error',
          name: tag,

          error: {
            'type': e.type.toString(),
            'message': e.message,
            'response': e.response?.data
          },
          stackTrace: e.stackTrace
      );
      rethrow;
    } catch (e, stackTrace) {
      developer.log('Validation Error',
          name: tag,

          error: e.toString(),
          stackTrace: stackTrace
      );
      rethrow;
    }
  }

  /// Delete a specific to-do log by ID
  Future<void> deleteTask(int id) async {
    try {
      final response = await dio.delete(
        '/api/v2/todos/user/todo-logs/$id',
        options: Options(
          validateStatus: (status) => status != null && status < 500,  headers: {
          'Authorization': 'Bearer ${userController.token}',
          'Content-Type': 'application/json',
        },
        ),
      );

      if (response.statusCode != 200 &&
          response.statusCode != 204 &&
          response.statusCode != 404) { // 404 might be acceptable if already deleted
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Failed to delete task with status ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception('Connection timeout while deleting task');
      }
      rethrow;
    }
  }

  Future<void> completeRoutine(int id) async {
    try {
      final response = await dio.post(
        '/routines/$id/complete',
        options: Options(
          validateStatus: (status) => status != null && status < 500,  headers: {
          'Authorization': 'Bearer ${userController.token}',
          'Content-Type': 'application/json',
        },
        ),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Failed to complete routine with status ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception('Connection timeout while completing routine');
      }
      rethrow;
    }
  }
}