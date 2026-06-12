import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/services/local_storage_service.dart';
import '../models/notification_model.dart';

class NotificationRepository {
  final http.Client _client;

  NotificationRepository({http.Client? client})
      : _client = client ?? http.Client();

  Future<List<NotificationModel>> fetchNotifications() async {
    final response = await _client.get(
      Uri.parse(ApiEndpoints.notifications),
      headers: LocalStorageService.getAuthHeaders(),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final body = jsonDecode(response.body);
      if (body['success'] == true && body['data'] is List) {
        return (body['data'] as List)
            .map((item) => NotificationModel.fromJson(item))
            .toList();
      }
      throw Exception(body['message'] ?? 'Failed to parse notifications');
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {}
      throw Exception(errorMessage ?? 'Failed to load notifications');
    }
  }

  Future<bool> markAllNotificationsRead() async {
    final response = await _client.put(
      Uri.parse(ApiEndpoints.markNotificationsRead),
      headers: LocalStorageService.getAuthHeaders(),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final body = jsonDecode(response.body);
      return body['success'] == true;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {}
      throw Exception(errorMessage ?? 'Failed to mark notifications as read');
    }
  }
}
