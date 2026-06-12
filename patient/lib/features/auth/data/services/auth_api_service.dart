// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../../core/services/navigation_service.dart';
import '../../presentation/pages/splash_screen.dart';

class AuthApiService {
  final http.Client _client;
  final Map<String, String> _cookies = {};
  String? _csrfTokenHeader;

  AuthApiService({http.Client? client}) : _client = client ?? http.Client();

  void _updateCookies(http.Response response) {
    // Check for x-csrf-token or csrf-token custom response headers
    if (response.headers.containsKey('x-csrf-token')) {
      _csrfTokenHeader = response.headers['x-csrf-token'];
    } else if (response.headers.containsKey('csrf-token')) {
      _csrfTokenHeader = response.headers['csrf-token'];
    }

    // Extract cookies from Set-Cookie header
    final setCookie = response.headers['set-cookie'];
    if (setCookie != null) {
      // Split cookies safely
      final cookiePairs = setCookie.split(RegExp(r',(?=[^;]*=)'));
      for (var pair in cookiePairs) {
        final parts = pair.split(';');
        if (parts.isNotEmpty) {
          final cookieKeyValue = parts[0].trim();
          final eqIndex = cookieKeyValue.indexOf('=');
          if (eqIndex != -1) {
            final name = cookieKeyValue.substring(0, eqIndex).trim();
            final value = cookieKeyValue.substring(eqIndex + 1).trim();
            _cookies[name] = value;
          }
        }
      }
    }
  }

  String? _getCookieHeader() {
    if (_cookies.isEmpty) return null;
    return _cookies.entries.map((e) => '${e.key}=${e.value}').join('; ');
  }

  String? _getCsrfToken() {
    if (_cookies.containsKey('XSRF-TOKEN')) {
      return Uri.decodeComponent(_cookies['XSRF-TOKEN']!);
    }
    if (_cookies.containsKey('_csrf')) {
      return Uri.decodeComponent(_cookies['_csrf']!);
    }
    return null;
  }

  Map<String, String> _getHeaders({String? contentType}) {
    final headers = LocalStorageService.getAuthHeaders();
    if (contentType != null) {
      headers['Content-Type'] = contentType;
    }

    // Inject persistent cookies
    final cookieVal = _getCookieHeader();
    if (cookieVal != null) {
      headers['Cookie'] = cookieVal;
    }

    // Inject CSRF token in headers
    final csrfToken = _csrfTokenHeader ?? _getCsrfToken();
    if (csrfToken != null) {
      headers['X-CSRF-Token'] = csrfToken;
      headers['X-XSRF-Token'] = csrfToken;
      headers['x-csrf-token'] = csrfToken;
    }

    return headers;
  }

  Future<void> _handleResponse(http.Response response) async {
    _updateCookies(response);
    if (response.statusCode == 401) {
      await _handleUnauthorized();
    } else {
      try {
        final body = jsonDecode(response.body);
        if (body is Map) {
          if (body['status'] == 401 ||
              body['code'] == 'UNAUTHORIZED' ||
              (body['message'] != null && body['message'].toString().contains('jwt expired')) ||
              (body['message'] != null && body['message'].toString().toLowerCase().contains('unauthorized'))) {
            await _handleUnauthorized();
          }
        }
      } catch (_) {
        // Not a JSON or other error
      }
    }
  }

  Future<void> _handleUnauthorized() async {
    if (LocalStorageService.hasToken()) {
      await LocalStorageService.clearTokens();
      NavigationService.navigateToAndRemoveUntil(const SplashScreen());
    }
  }

  Future<Map<String, dynamic>> initiateLogin({
    required String regId,
    required String mobile,
    required String countryCode,
  }) async {
    final response = await _client.post(
      Uri.parse(ApiEndpoints.initiateLogin),
      headers: _getHeaders(contentType: 'application/json'),
      body: jsonEncode({
        'regId': regId,
        'mobile': mobile,
        'countryCode': countryCode,
      }),
    );

    // Print raw API response details to console
    print('=== API RESPONSE: INITIATE LOGIN ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('=====================================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {
        // JSON parsing failed
      }
      throw Exception(errorMessage ?? 'Failed to initiate login');
    }
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String regId,
    required String otp,
  }) async {
    final response = await _client.post(
      Uri.parse(ApiEndpoints.verifyOtp),
      headers: _getHeaders(contentType: 'application/json'),
      body: jsonEncode({
        'regId': regId,
        'otp': otp,
      }),
    );

    // Print raw API response details to console
    print('=== API RESPONSE: VERIFY OTP ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('=================================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {
        // JSON parsing failed
      }
      throw Exception(errorMessage ?? 'Failed to verify OTP');
    }
  }

  Future<Map<String, dynamic>> fetchMyDoctors() async {
    final response = await _client.get(
      Uri.parse(ApiEndpoints.myDoctors),
      headers: _getHeaders(),
    );

    // Print raw API response details to console
    print('=== API RESPONSE: MY DOCTORS ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('=================================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {
        // JSON parsing failed
      }
      throw Exception(errorMessage ?? 'Failed to fetch doctor details');
    }
  }

  Future<Map<String, dynamic>> fetchNextSession() async {
    final response = await _client.get(
      Uri.parse(ApiEndpoints.nextSession),
      headers: _getHeaders(),
    );

    // Print raw API response details to console
    print('=== API RESPONSE: NEXT SESSION ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('==================================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {
        // JSON parsing failed
      }
      throw Exception(errorMessage ?? 'Failed to fetch next session details');
    }
  }

  Future<Map<String, dynamic>> fetchProfile() async {
    final response = await _client.get(
      Uri.parse(ApiEndpoints.profile),
      headers: _getHeaders(),
    );

    // Print raw API response details to console
    print('=== API RESPONSE: PROFILE ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('==============================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {
        // JSON parsing failed
      }
      throw Exception(errorMessage ?? 'Failed to fetch profile details');
    }
  }

  Future<Map<String, dynamic>> fetchMoodOptions() async {
    final response = await _client.get(
      Uri.parse(ApiEndpoints.moodOptions),
      headers: _getHeaders(),
    );

    // Print raw API response details to console
    print('=== API RESPONSE: MOOD OPTIONS ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('===================================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {
        // JSON parsing failed
      }
      throw Exception(errorMessage ?? 'Failed to fetch mood options');
    }
  }

  Future<Map<String, dynamic>> submitCheckIn({
    required String feeling,
    required String note,
    required List<String> tags,
    required bool shared,
  }) async {
    final payload = {
      "feeling": feeling,
      "note": note,
      "tags": tags,
      "shared": shared,
    };

    // Print raw API request payload to console
    print('=== API REQUEST: SUBMIT CHECK-IN ===');
    print('Endpoint: ${ApiEndpoints.checkIn}');
    print('Payload: ${jsonEncode(payload)}');
    print('====================================');

    final response = await _client.post(
      Uri.parse(ApiEndpoints.checkIn),
      headers: _getHeaders(contentType: 'application/json'),
      body: jsonEncode(payload),
    );

    // Print raw API response details to console
    print('=== API RESPONSE: SUBMIT CHECK-IN ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('=====================================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {
        // JSON parsing failed
      }
      throw Exception(errorMessage ?? 'Failed to submit check-in');
    }
  }

  Future<Map<String, dynamic>> fetchCheckInHistory({
    required String range,
    String? tag,
  }) async {
    final token = LocalStorageService.getAccessToken();

    String url = '${ApiEndpoints.checkInHistory}?range=$range';
    if (tag != null && tag != 'All') {
      url += '&tags=$tag';
    }

    print('=== API REQUEST: FETCH CHECK-IN HISTORY ===');
    print('URL: $url');
    print('Headers: {Authorization: Bearer $token}');
    print('===========================================');

    final response = await _client.get(
      Uri.parse(url),
      headers: _getHeaders(),
    );

    // Print raw API response details to console
    print('=== API RESPONSE: FETCH CHECK-IN HISTORY ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('============================================');

    await _handleResponse(response);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {
        // JSON parsing failed
      }
      throw Exception(errorMessage ?? 'Failed to fetch check-in history');
    }
  }

  Future<Map<String, dynamic>> fetchSessions() async {
    final response = await _client.get(
      Uri.parse(ApiEndpoints.sessions),
      headers: _getHeaders(),
    );

    print('=== API RESPONSE: FETCH SESSIONS ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('====================================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {
        // JSON parsing failed
      }
      throw Exception(errorMessage ?? 'Failed to fetch sessions');
    }
  }

  Future<Map<String, dynamic>> fetchPrepareInputs() async {
    final response = await _client.get(
      Uri.parse(ApiEndpoints.prepareInputs),
      headers: _getHeaders(),
    );

    print('=== API RESPONSE: FETCH PREPARE INPUTS ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('===========================================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {}
      throw Exception(errorMessage ?? 'Failed to fetch prepare inputs');
    }
  }

  Future<Map<String, dynamic>> submitPrepareSessions({
    required String bookingId,
    required String moodValue,
    required String mindText,
    required List<String> topicsToDiscuss,
    required bool sharedWithDoctor,
  }) async {
    final response = await _client.post(
      Uri.parse(ApiEndpoints.prepareSessions),
      headers: _getHeaders(contentType: 'application/json'),
      body: jsonEncode({
        'booking_id': bookingId,
        'mood_value': moodValue,
        'mind_text': mindText,
        'topics_to_discuss': topicsToDiscuss,
        'shared_with_doctor': sharedWithDoctor,
      }),
    );

    print('=== API RESPONSE: SUBMIT PREPARE SESSIONS ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('=============================================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {}
      throw Exception(errorMessage ?? 'Failed to submit prepare sessions');
    }
  }

  Future<Map<String, dynamic>> fetchLatestAppointment() async {
    final response = await _client.get(
      Uri.parse(ApiEndpoints.latestAppointment),
      headers: _getHeaders(),
    );

    print('=== API RESPONSE: LATEST APPOINTMENT ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('=========================================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {}
      throw Exception(errorMessage ?? 'Failed to fetch latest appointment');
    }
  }

  Future<Map<String, dynamic>> fetchContacts() async {
    final response = await _client.get(
      Uri.parse(ApiEndpoints.contacts),
      headers: _getHeaders(),
    );

    print('=== API RESPONSE: FETCH CONTACTS ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('====================================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {}
      throw Exception(errorMessage ?? 'Failed to fetch contacts');
    }
  }

  Future<Map<String, dynamic>> fetchUnreadCount() async {
    final response = await _client.get(
      Uri.parse(ApiEndpoints.unreadCount),
      headers: _getHeaders(),
    );

    print('=== API RESPONSE: FETCH UNREAD COUNT ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('=========================================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {}
      throw Exception(errorMessage ?? 'Failed to fetch unread count');
    }
  }

  Future<Map<String, dynamic>> fetchChatHistory(String contactId) async {
    final response = await _client.get(
      Uri.parse(ApiEndpoints.history(contactId)),
      headers: _getHeaders(),
    );

    print('=== API RESPONSE: FETCH CHAT HISTORY ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('=========================================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {}
      throw Exception(errorMessage ?? 'Failed to fetch chat history');
    }
  }

  Future<Map<String, dynamic>> sendMessage({
    required String recipientId,
    required String content,
    String type = 'text',
    bool isEncrypted = true,
  }) async {
    final response = await _client.post(
      Uri.parse(ApiEndpoints.sendMessage),
      headers: _getHeaders(contentType: 'application/json'),
      body: jsonEncode({
        'recipientId': recipientId,
        'content': content,
        'type': type,
        'isEncrypted': isEncrypted,
      }),
    );

    print('=== API RESPONSE: SEND MESSAGE ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('===================================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {}
      throw Exception(errorMessage ?? 'Failed to send message');
    }
  }

  Future<Map<String, dynamic>> markMessagesRead(String contactId) async {
    final response = await _client.post(
      Uri.parse(ApiEndpoints.markRead(contactId)),
      headers: _getHeaders(),
    );

    print('=== API RESPONSE: MARK MESSAGES READ ===');
    print('Status Code: ${response.statusCode}');
    print('Body: ${response.body}');
    print('========================================');

    await _handleResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String? errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage = errorBody['message']?.toString();
        }
      } catch (_) {}
      throw Exception(errorMessage ?? 'Failed to mark messages as read');
    }
  }
}
