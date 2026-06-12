// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:patient/core/theme/app_colors.dart';
import 'package:patient/core/widgets/app_toast.dart';
import 'package:patient/core/widgets/app_loading_indicator.dart';
import 'package:patient/core/widgets/pulsing_skeleton.dart';
import '../bloc/history_bloc/history_bloc.dart';
import '../bloc/history_bloc/history_event.dart';
import '../bloc/history_bloc/history_state.dart';

class MoodHistoryPage extends StatefulWidget {
  const MoodHistoryPage({super.key});

  @override
  State<MoodHistoryPage> createState() => _MoodHistoryPageState();
}

class _MoodHistoryPageState extends State<MoodHistoryPage> {
  String _selectedRange = '7 Days';
  String _selectedTag = 'All';
  HistoryModel? _cachedHistory;

  final List<String> _ranges = ['7 Days', '30 Days', '90 Days'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HistoryBloc>().add(
        FetchHistoryEvent(range: '7d', tag: null),
      );
    });
  }

  String _getApiRange(String uiRange) {
    switch (uiRange) {
      case '7 Days':
        return '7d';
      case '30 Days':
        return '30d';
      case '90 Days':
        return '90d';
      default:
        return '7d';
    }
  }

  String _getFeelingEmoji(String feeling) {
    switch (feeling.toLowerCase()) {
      case 'awful':
        return '☹️';
      case 'low':
      case 'down':
        return '🙁';
      case 'ok':
      case 'okay':
        return '😐';
      case 'good':
        return '🙂';
      case 'great':
        return '😄';
      default:
        return '😐';
    }
  }

  double _calculateAverage(List<HistoryEntry> entries) {
    if (entries.isEmpty) return 0.0;
    double sum = 0.0;
    for (var entry in entries) {
      switch (entry.feeling.toLowerCase()) {
        case 'great':
          sum += 5;
          break;
        case 'good':
          sum += 4;
          break;
        case 'ok':
        case 'okay':
          sum += 3;
          break;
        case 'low':
        case 'down':
          sum += 2;
          break;
        case 'awful':
          sum += 1;
          break;
        default:
          sum += 3;
      }
    }
    return double.parse((sum / entries.length).toStringAsFixed(1));
  }

  String _capitalize(String s) {
    if (s.isEmpty) return '';
    return '${s[0].toUpperCase()}${s.substring(1)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Premium App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: AppColors.textDark,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  const Text(
                    'Mood History',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      AppToast.showSuccess(context, 'Exporting history...');
                    },
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.ios_share_rounded,
                          color: AppColors.textDark,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Segmented Range Selector (Static so it doesn't redraw/reset state on loading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: _ranges.map((range) {
                    final isSelected = _selectedRange == range;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedRange = range;
                          });
                          context.read<HistoryBloc>().add(
                            FetchHistoryEvent(
                              range: _getApiRange(range),
                              tag: _selectedTag == 'All' ? null : _selectedTag,
                            ),
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Center(
                            child: Text(
                              range,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: isSelected
                                    ? AppColors.textDark
                                    : AppColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: BlocBuilder<HistoryBloc, HistoryState>(
                builder: (context, state) {
                  if (state is HistorySuccessState) {
                    _cachedHistory = state.history;
                  }

                  final hasCache = _cachedHistory != null;

                  if ((state is HistoryLoadingState ||
                          state is HistoryInitialState) &&
                      !hasCache) {
                    return const HistorySkeleton();
                  }

                  if (state is HistoryFailureState && !hasCache) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: Colors.redAccent,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              state.error,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                context.read<HistoryBloc>().add(
                                  FetchHistoryEvent(
                                    range: _getApiRange(_selectedRange),
                                    tag: _selectedTag == 'All'
                                        ? null
                                        : _selectedTag,
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.buttonColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (hasCache) {
                    final history = _cachedHistory!;
                    final averageScore = _calculateAverage(history.entries);

                    // Dynamic Tag Filters
                    final availableTags = ['All', ...history.availableTags];

                    return Stack(
                      children: [
                        SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // 2. Stats and Chart Card
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.02),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'LAST ${_selectedRange.toUpperCase()}',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: Colors.grey.shade500,
                                                letterSpacing: 1.1,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.baseline,
                                              textBaseline:
                                                  TextBaseline.alphabetic,
                                              children: [
                                                Text(
                                                  history.entries.isEmpty
                                                      ? '0.0'
                                                      : '$averageScore',
                                                  style: const TextStyle(
                                                    fontSize: 36,
                                                    fontWeight: FontWeight.w900,
                                                    color: AppColors.textDark,
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '/ 5 avg',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.grey.shade400,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE8F5E9),
                                            borderRadius: BorderRadius.circular(
                                              30,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: const [
                                              Icon(
                                                Icons.trending_up_rounded,
                                                color: Color(0xFF2E7D32),
                                                size: 14,
                                              ),
                                              SizedBox(width: 4),
                                              Text(
                                                'Trending up',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w800,
                                                  color: Color(0xFF2E7D32),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 24),

                                    // Dynamic custom painted line chart
                                    SizedBox(
                                      height: 140,
                                      child: history.entries.isEmpty
                                          ? Center(
                                              child: Text(
                                                'No chart data',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.grey.shade400,
                                                ),
                                              ),
                                            )
                                          : CustomPaint(
                                              size: Size.infinite,
                                              painter: LineChartPainter(
                                                history.entries,
                                              ),
                                            ),
                                    ),
                                    const SizedBox(height: 12),

                                    // Dynamic Days labels
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: _getChartDayLabels(
                                        history.entries,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),

                              // 3. Tag Filters Row
                              Text(
                                'FILTER BY TAG',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.grey.shade500,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              const SizedBox(height: 12),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                child: Row(
                                  children: availableTags.map((tag) {
                                    final isSelected = _selectedTag == tag;
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedTag = tag;
                                        });
                                        context.read<HistoryBloc>().add(
                                          FetchHistoryEvent(
                                            range: _getApiRange(_selectedRange),
                                            tag: tag == 'All' ? null : tag,
                                          ),
                                        );
                                      },
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 150,
                                        ),
                                        margin: const EdgeInsets.only(right: 8),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? AppColors.buttonColor
                                              : Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),
                                          border: Border.all(
                                            color: isSelected
                                                ? Colors.transparent
                                                : Colors.grey.shade200,
                                            width: 1,
                                          ),
                                        ),
                                        child: Text(
                                          tag,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: isSelected
                                                ? Colors.white
                                                : AppColors.textDark,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                              const SizedBox(height: 28),

                              // 4. Recent Entries Section
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Recent Entries',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  Text(
                                    '${history.totalEntries} entries',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade400,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Entries List View
                              history.entries.isEmpty
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 40,
                                      ),
                                      child: Center(
                                        child: Column(
                                          children: [
                                            Icon(
                                              Icons.sentiment_neutral_rounded,
                                              size: 40,
                                              color: Colors.grey.shade300,
                                            ),
                                            const SizedBox(height: 12),
                                            Text(
                                              'No logs recorded for this tag',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.grey.shade400,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : ListView.separated(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: history.entries.length,
                                      separatorBuilder: (context, index) =>
                                          const SizedBox(height: 12),
                                      itemBuilder: (context, index) {
                                        final entry = history.entries[index];
                                        final moodEmoji = _getFeelingEmoji(
                                          entry.feeling,
                                        );
                                        final firstTag = entry.tags.isNotEmpty
                                            ? entry.tags.first
                                            : '';

                                        return Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(
                                                  0.01,
                                                ),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          padding: const EdgeInsets.all(16),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              // Avatar circle with Emoji
                                              Container(
                                                width: 44,
                                                height: 44,
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade100,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    moodEmoji,
                                                    style: const TextStyle(
                                                      fontSize: 22,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 14),

                                              // Details
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Expanded(
                                                          child: Row(
                                                            children: [
                                                              Text(
                                                                _capitalize(
                                                                  entry.feeling,
                                                                ),
                                                                style: const TextStyle(
                                                                  fontSize: 15,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w800,
                                                                  color: AppColors
                                                                      .textDark,
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                width: 6,
                                                              ),
                                                              Expanded(
                                                                child: Text(
                                                                  '• ${entry.formattedDay} • ${entry.formattedTime}',
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  style: TextStyle(
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    color: Colors
                                                                        .grey
                                                                        .shade400,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        // Tag pill
                                                        if (firstTag.isNotEmpty)
                                                          Container(
                                                            decoration:
                                                                BoxDecoration(
                                                                  color: Colors
                                                                      .grey
                                                                      .shade100,
                                                                  borderRadius:
                                                                      BorderRadius.circular(
                                                                        12,
                                                                      ),
                                                                ),
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal: 8,
                                                                  vertical: 4,
                                                                ),
                                                            child: Text(
                                                              firstTag
                                                                  .toLowerCase(),
                                                              style: TextStyle(
                                                                fontSize: 11,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                color: Colors
                                                                    .grey
                                                                    .shade600,
                                                              ),
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                    if (entry
                                                        .note
                                                        .isNotEmpty) ...[
                                                      const SizedBox(height: 6),
                                                      Text(
                                                        entry.note,
                                                        style: TextStyle(
                                                          fontSize: 13.5,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: Colors
                                                              .grey
                                                              .shade600,
                                                          height: 1.3,
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                              const SizedBox(height: 30),
                            ],
                          ),
                        ),
                        if (state is HistoryLoadingState)
                          Container(
                            color: Colors.white.withOpacity(0.55),
                            child: const Center(
                              child: AppLoadingIndicator(
                                color: AppColors.buttonColor,
                              ),
                            ),
                          ),
                      ],
                    );
                  }

                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Dynamic calendar day labels for the bottom of the chart
  List<Widget> _getChartDayLabels(List<HistoryEntry> entries) {
    final now = DateTime.now();
    final List<String> weekdays = [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];

    final List<Widget> widgets = [];
    for (int i = 4; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final isToday = i == 0;
      final label = isToday ? 'Today' : weekdays[date.weekday - 1];

      widgets.add(
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
            color: isToday ? AppColors.textDark : AppColors.textMuted,
          ),
        ),
      );
    }
    return widgets;
  }
}

// Gorgeous Custom Painted Line Chart with gradient fills and dynamic highlight nodes
class LineChartPainter extends CustomPainter {
  final List<HistoryEntry> entries;
  LineChartPainter(this.entries);

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    if (entries.isEmpty) return;

    // Map chronologically (oldest to newest)
    final chronological = entries.take(5).toList().reversed.toList();
    final count = chronological.length;

    final List<Offset> points = [];
    final double stepX = count > 1 ? width / (count - 1) : width;

    for (int i = 0; i < count; i++) {
      final entry = chronological[i];
      double rating = 3.0;
      switch (entry.feeling.toLowerCase()) {
        case 'great':
          rating = 5.0;
          break;
        case 'good':
          rating = 4.0;
          break;
        case 'ok':
        case 'okay':
          rating = 3.0;
          break;
        case 'low':
        case 'down':
          rating = 2.0;
          break;
        case 'awful':
          rating = 1.0;
          break;
      }

      // Map rating (1 to 5) to height coordinates (5 is top, 1 is bottom)
      final x = i * stepX;
      final y =
          height - ((rating - 1) / 4.0) * (height * 0.7) - (height * 0.15);
      points.add(Offset(x, y));
    }

    // 1. Special casing if only 1 entry is present to draw a premium flat line
    if (count == 1) {
      final p = points.first;

      final fillPath = Path()
        ..moveTo(0, height)
        ..lineTo(0, p.dy)
        ..lineTo(width, p.dy)
        ..lineTo(width, height)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.buttonColor.withOpacity(0.12),
            AppColors.buttonColor.withOpacity(0.0),
          ],
        ).createShader(Rect.fromLTRB(0, 0, width, height))
        ..style = PaintingStyle.fill;

      canvas.drawPath(fillPath, fillPaint);

      final strokePaint = Paint()
        ..color = AppColors.buttonColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(Offset(0, p.dy), Offset(width, p.dy), strokePaint);

      // Node placed at the far right corresponding with 'Today' label
      final todayPoint = Offset(width, p.dy);
      final currentOrangePaint = Paint()
        ..color = const Color(0xFFFB8C00)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(todayPoint, 5.5, currentOrangePaint);
      canvas.drawCircle(
        todayPoint,
        5.5,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      return;
    }

    // 2. Draw smooth gradient background underneath path
    final fillPath = Path()
      ..moveTo(points.first.dx, height)
      ..lineTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      final p0 = points[i - 1];
      final p1 = points[i];
      final xc = (p0.dx + p1.dx) / 2;
      final yc = (p0.dy + p1.dy) / 2;
      fillPath.quadraticBezierTo(p0.dx, p0.dy, xc, yc);
    }
    fillPath.lineTo(points.last.dx, points.last.dy);
    fillPath.lineTo(points.last.dx, height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.buttonColor.withOpacity(0.15),
          AppColors.buttonColor.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTRB(0, 0, width, height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // 3. Draw smooth stroke curve path
    final strokePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final p0 = points[i - 1];
      final p1 = points[i];
      final xc = (p0.dx + p1.dx) / 2;
      final yc = (p0.dy + p1.dy) / 2;
      strokePath.quadraticBezierTo(p0.dx, p0.dy, xc, yc);
    }
    strokePath.lineTo(points.last.dx, points.last.dy);

    final strokePaint = Paint()
      ..color = AppColors.buttonColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(strokePath, strokePaint);

    // 4. Draw dot nodes with circular background highlights
    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final dotBorderPaint = Paint()
      ..color = AppColors.buttonColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    for (int i = 0; i < points.length; i++) {
      final p = points[i];

      if (i == points.length - 1) {
        // Highlighting current today node with accent orange dot matches specification
        final currentOrangePaint = Paint()
          ..color = const Color(0xFFFB8C00)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(p, 5.5, currentOrangePaint);
        canvas.drawCircle(
          p,
          5.5,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      } else {
        canvas.drawCircle(p, 4.5, dotPaint);
        canvas.drawCircle(p, 4.5, dotBorderPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Gorgeous full-page pulsing skeleton representation of the Mood History dashboard
class HistorySkeleton extends StatelessWidget {
  const HistorySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Stats and Chart Skeleton Card
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.01),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        PulsingSkeleton(width: 80, height: 12),
                        SizedBox(height: 8),
                        PulsingSkeleton(width: 140, height: 32),
                      ],
                    ),
                    const PulsingSkeleton(
                      width: 100,
                      height: 28,
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Chart area skeleton
                const PulsingSkeleton(
                  width: double.infinity,
                  height: 120,
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                ),
                const SizedBox(height: 16),

                // Day labels skeleton
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    PulsingSkeleton(width: 36, height: 12),
                    PulsingSkeleton(width: 36, height: 12),
                    PulsingSkeleton(width: 36, height: 12),
                    PulsingSkeleton(width: 36, height: 12),
                    PulsingSkeleton(width: 36, height: 12),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // 2. Filter by Tag section skeleton
          const PulsingSkeleton(width: 100, height: 12),
          const SizedBox(height: 14),
          Row(
            children: const [
              PulsingSkeleton(
                width: 60,
                height: 34,
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              SizedBox(width: 8),
              PulsingSkeleton(
                width: 80,
                height: 34,
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              SizedBox(width: 8),
              PulsingSkeleton(
                width: 70,
                height: 34,
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              SizedBox(width: 8),
              PulsingSkeleton(
                width: 75,
                height: 34,
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // 3. Recent Entries skeleton title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              PulsingSkeleton(width: 120, height: 20),
              PulsingSkeleton(width: 60, height: 12),
            ],
          ),
          const SizedBox(height: 16),

          // Recent entries list skeleton
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 2,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.01),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const PulsingSkeleton(
                      width: 44,
                      height: 44,
                      borderRadius: BorderRadius.all(Radius.circular(22)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              PulsingSkeleton(width: 140, height: 14),
                              PulsingSkeleton(
                                width: 50,
                                height: 18,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(10),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const PulsingSkeleton(
                            width: double.infinity,
                            height: 12,
                          ),
                          const SizedBox(height: 6),
                          const PulsingSkeleton(width: 180, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
