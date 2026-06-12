import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_toast.dart';
import '../bloc/sessions_bloc.dart';
import '../bloc/sessions_event.dart';
import '../bloc/sessions_state.dart';
import '../widgets/sessions_skeleton.dart';
import '../widgets/request_session_bottom_sheet.dart';
import '../widgets/upcoming_tab_content.dart';
import '../widgets/past_tab_content.dart';
import '../widgets/requests_tab_content.dart';

class SessionsPage extends StatefulWidget {
  const SessionsPage({super.key});

  @override
  State<SessionsPage> createState() => _SessionsPageState();
}

class _SessionsPageState extends State<SessionsPage>
    with SingleTickerProviderStateMixin {
  int _activeTabIndex = 0; // 0: Upcoming, 1: Past, 2: Requests

  @override
  void initState() {
    super.initState();
    context.read<SessionsBloc>().add(FetchSessionsEvent());
  }

  void _handleMeetingLink(BuildContext context, String? meetingLink) {
    if (meetingLink == null || meetingLink.trim().isEmpty) {
      AppToast.showError(context, 'Meeting link is not available yet.');
    } else {
      AppToast.showSuccess(context, 'Opening session link: $meetingLink');
    }
  }

  void _showRequestBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return const RequestSessionBottomSheet();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<SessionsBloc, SessionsState>(
          builder: (context, state) {
            // 1. Loading State (Shimmer Skeleton Loader)
            if (state is SessionsLoadingState ||
                state is SessionsInitialState) {
              return const SessionsSkeleton();
            }

            // 2. Failure State
            if (state is SessionsFailureState) {
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFEF5350),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.error_outline_rounded,
                          color: Color(0xFFC62828),
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Failed to load sessions',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.errorMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          context.read<SessionsBloc>().add(
                            FetchSessionsEvent(),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.buttonColor,
                          minimumSize: const Size(180, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Retry Loading',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            // 3. Success State
            List<dynamic> upcomingList = [];
            List<dynamic> pastList = [];
            if (state is SessionsSuccessState) {
              upcomingList = state.upcomingSessions;
              pastList = state.pastSessions;
            }

            final totalCompleted = pastList.length;
            final totalToday = upcomingList
                .where((s) => s['isToday'] == true)
                .length;
            final totalWeeks = 12; // Static or dynamic based on preference

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Navigation Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Spacer(),
                      const Text(
                        'Sessions',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w300,
                          color: AppColors.textDark,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.grey.shade200,
                            width: 1.2,
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.tune_rounded,
                            color: AppColors.textDark,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Headline and stats
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your sessions',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w300,
                          color: AppColors.textDark,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$totalWeeks weeks • $totalCompleted completed • $totalToday today',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Tab Bar Selection row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildTabItem('Upcoming', upcomingList.length, 0),
                      _buildTabItem('Past', pastList.length, 1),
                      _buildTabItem('Requests', 0, 2),
                    ],
                  ),
                ),

                // Thin divider line beneath tabs
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(height: 1.2, color: Colors.grey.shade200),
                ),

                const SizedBox(height: 16),

                // Main Scrollable List Body
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      context.read<SessionsBloc>().add(FetchSessionsEvent());
                    },
                    color: AppColors.buttonColor,
                    backgroundColor: Colors.white,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: _activeTabIndex == 0
                            ? _buildUpcomingTabContent(upcomingList)
                            : _activeTabIndex == 1
                            ? _buildPastTabContent(pastList)
                            : _buildRequestsTabContent(),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Helper widget to construct the custom tabs
  Widget _buildTabItem(String title, int count, int index) {
    final isSelected = _activeTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeTabIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    color: isSelected
                        ? AppColors.buttonColor
                        : AppColors.textMuted,
                  ),
                ),
                Text(
                  ' • $count',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w400,
                    color: isSelected
                        ? AppColors.buttonColor
                        : AppColors.textLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isSelected ? 80 : 0,
              height: 2.5,
              decoration: BoxDecoration(
                color: AppColors.buttonColor,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // UPCOMING TAB CONTENT
  // ----------------------------------------------------
  Widget _buildUpcomingTabContent(List<dynamic> list) {
    return UpcomingTabContent(
      list: list,
      onTapVideo: (meetingLink) => _handleMeetingLink(context, meetingLink),
      onRequestAdditional: _showRequestBottomSheet,
    );
  }

  // ----------------------------------------------------
  // PAST TAB CONTENT
  // ----------------------------------------------------
  Widget _buildPastTabContent(List<dynamic> list) {
    return PastTabContent(
      list: list,
      onTapVideo: (meetingLink) => _handleMeetingLink(context, meetingLink),
    );
  }

  // ----------------------------------------------------
  // REQUESTS TAB CONTENT
  // ----------------------------------------------------
  Widget _buildRequestsTabContent() {
    return RequestsTabContent(
      onRequestAdditional: _showRequestBottomSheet,
    );
  }
}
