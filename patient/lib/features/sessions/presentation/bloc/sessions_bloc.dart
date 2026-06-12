import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/data/services/auth_api_service.dart';
import 'sessions_event.dart';
import 'sessions_state.dart';

class SessionsBloc extends Bloc<SessionsEvent, SessionsState> {
  final AuthApiService _apiService;

  SessionsBloc({AuthApiService? apiService})
      : _apiService = apiService ?? AuthApiService(),
        super(SessionsInitialState()) {
    on<FetchSessionsEvent>(_onFetchSessions);
  }

  Future<void> _onFetchSessions(
    FetchSessionsEvent event,
    Emitter<SessionsState> emit,
  ) async {
    emit(SessionsLoadingState());
    try {
      final nextResponse = await _apiService.fetchNextSession();
      final nextSuccess = nextResponse['success'] as bool? ?? false;
      final nextData = nextResponse['data'];

      final latestResponse = await _apiService.fetchLatestAppointment();
      final latestSuccess = latestResponse['success'] as bool? ?? false;
      final latestData = latestResponse['data'];

      final List<Map<String, dynamic>> parsedSessions = [];
      final DateTime now = DateTime.now();

      final List<dynamic> itemsToParse = [];
      if (nextSuccess && nextData != null && nextData is Map<String, dynamic>) {
        itemsToParse.add(nextData);
      }
      if (latestSuccess && latestData != null && latestData is Map<String, dynamic>) {
        itemsToParse.add(latestData);
      }

      for (var item in itemsToParse) {
        if (item is! Map<String, dynamic>) continue;

        // Parse booking date & time
        DateTime bookingDateTime = now;
        String bookingTime = item['booking_time'] ?? '00:00';
        int hour = 0;
        int minute = 0;

        if (bookingTime.contains(':')) {
          final parts = bookingTime.split(':');
          if (parts.length >= 2) {
            hour = int.tryParse(parts[0]) ?? 0;
            minute = int.tryParse(parts[1]) ?? 0;
          }
        }

        if (item['booking_date'] != null) {
          try {
            final parsedDate = DateTime.parse(item['booking_date']);
            bookingDateTime = DateTime(
              parsedDate.year,
              parsedDate.month,
              parsedDate.day,
              hour,
              minute,
            );
          } catch (_) {}
        }

        // Parse and format weekday index
        int weekdayIndex = bookingDateTime.weekday - 1;
        if (weekdayIndex < 0 || weekdayIndex > 6) weekdayIndex = 0;
        String dateDay = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'][weekdayIndex];

        // Parse and format month index
        int monthIndex = bookingDateTime.month - 1;
        if (monthIndex < 0 || monthIndex > 11) monthIndex = 0;
        String dateMonth = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'][monthIndex];

        String dateNumber = bookingDateTime.day.toString().padLeft(2, '0');

        // Format 12-hour display time
        String formattedTime = bookingTime;
        if (bookingTime.contains(':')) {
          String ampm = hour >= 12 ? 'PM' : 'AM';
          int displayHour = hour % 12;
          if (displayHour == 0) displayHour = 12;
          String displayMinute = minute.toString().padLeft(2, '0');
          formattedTime = '$displayHour:$displayMinute $ampm';
        }

        // Format doctor name beautifully
        String rawDoctorName = item['doctor_name'] ?? 'Dr. Athul M B';
        rawDoctorName = rawDoctorName.trim().replaceAll(RegExp(r'\s+'), ' ');
        String doctorName = rawDoctorName.split(' ').map((word) {
          if (word.isEmpty) return '';
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        }).join(' ');

        // Format consultation type
        String consultationType = item['consultation_type'] ?? 'video';
        String type = consultationType.toLowerCase() == 'hospital' ? 'In-person' : 'Video';

        // Calculate category and status dynamically
        final DateTime todayDateOnly = DateTime(now.year, now.month, now.day);
        final DateTime bookingDateOnly = DateTime(bookingDateTime.year, bookingDateTime.month, bookingDateTime.day);
        final daysDiff = bookingDateOnly.difference(todayDateOnly).inDays;

        String category = 'LATER';
        if (daysDiff == 0) {
          category = 'TODAY';
        } else if (daysDiff > 0 && daysDiff <= 7) {
          category = 'THIS WEEK';
        }

        String rawStatus = item['status'] ?? 'pending';
        String status = rawStatus.toLowerCase();
        
        if (status == 'confirmed') {
          if (daysDiff == 0) {
            final difference = bookingDateTime.difference(now);
            if (difference.isNegative) {
              status = 'Confirmed';
            } else {
              final hours = difference.inHours;
              final minutes = difference.inMinutes % 60;
              if (hours > 0) {
                status = 'In ${hours}h ${minutes}m';
              } else {
                status = 'In ${minutes}m';
              }
            }
          } else {
            status = 'Confirmed';
          }
        } else if (status == 'completed') {
          status = 'Completed';
        } else if (status == 'pending') {
          status = 'Awaiting confirm';
        } else {
          status = status[0].toUpperCase() + status.substring(1);
        }

        parsedSessions.add({
          'id': item['id']?.toString() ?? '',
          'dateDay': dateDay,
          'dateNumber': dateNumber,
          'dateMonth': dateMonth,
          'time': formattedTime,
          'duration': '50 min',
          'doctorName': doctorName,
          'doctorAvatar': item['doctor_avatar']?.toString() ?? '',
          'type': type,
          'status': status,
          'isToday': daysDiff == 0,
          'isCompleted': rawStatus.toLowerCase() == 'completed' || rawStatus.toLowerCase() == 'cancelled',
          'bookingDateTime': bookingDateTime,
          'category': category,
          'meetingLink': item['meeting_link']?.toString() ?? '',
          'session_type': item['session_type']?.toString() ?? 'Individual Therapy',
        });
      }

      // Filter & Sort
      // Upcoming list: sorted ascending (soonest first!)
      final List<Map<String, dynamic>> upcoming = parsedSessions
          .where((s) => s['isCompleted'] == false)
          .toList();
      upcoming.sort((a, b) => (a['bookingDateTime'] as DateTime).compareTo(b['bookingDateTime'] as DateTime));

      // Past list: sorted descending (most recently completed first!)
      final List<Map<String, dynamic>> past = parsedSessions
          .where((s) => s['isCompleted'] == true)
          .toList();
      past.sort((a, b) => (b['bookingDateTime'] as DateTime).compareTo(a['bookingDateTime'] as DateTime));

      emit(SessionsSuccessState(
        upcomingSessions: upcoming,
        pastSessions: past,
      ));
    } catch (e) {
      emit(SessionsFailureState(
        e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }
}
