// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:patient/core/theme/app_colors.dart';

class ChatInput extends StatefulWidget {
  final ValueChanged<String> onSend;
  final VoidCallback onShareMoodLog;
  final VoidCallback onShareVoiceNote;

  const ChatInput({
    super.key,
    required this.onSend,
    required this.onShareMoodLog,
    required this.onShareVoiceNote,
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final TextEditingController _controller = TextEditingController();
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleTextChange);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChange);
    _controller.dispose();
    super.dispose();
  }

  void _handleTextChange() {
    final bool hasText = _controller.text.trim().isNotEmpty;
    if (hasText != _isTyping) {
      setState(() {
        _isTyping = hasText;
      });
    }
  }

  void _submitMessage() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      widget.onSend(text);
      _controller.clear();
    }
  }

  Widget _buildGridItem({
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required String label,
    String? badgeText,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                if (badgeText != null)
                  Positioned(
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2C2825), // Dark charcoal badge
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        badgeText,
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(
              left: 18,
              right: 18,
              top: 12,
              bottom: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Pull bar indicator
                Center(
                  child: Container(
                    width: 38,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Title Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Attach to message',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Georgia',
                        color: AppColors.textDark,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textLight,
                        size: 20,
                      ),
                    ),
                  ],
                ),

                // Voice Note Recorder Container
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    widget.onShareVoiceNote();
                  },
                  child: Container(
                    margin: const EdgeInsets.only(top: 16, bottom: 20),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [
                          Color(0xFF1B223C), // Midnight navy
                          Color(0xFF38251C), // Deep chocolate
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        // Orange mic button with translucent ring
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE29F3A).withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE29F3A),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.mic_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        // Text info details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'HOLD TO RECORD',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFE29F3A),
                                  letterSpacing: 0.8,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Voice note • up to 3 min',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              SizedBox(height: 1),
                              Text(
                                'Slide up to lock recording • slide left to cancel.',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white60,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Grid Row 1
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildGridItem(
                      icon: Icons.sentiment_satisfied_alt_outlined,
                      iconColor: const Color(0xFF152376),
                      backgroundColor: const Color(
                        0xFFEFF3F8,
                      ), // Soft blue-grey
                      label: 'Mood log',
                      badgeText: 'Today',
                      onTap: () {
                        Navigator.pop(context);
                        widget.onShareMoodLog();
                      },
                    ),
                    _buildGridItem(
                      icon: Icons.menu_book_outlined,
                      iconColor: const Color(0xFFB57C3D),
                      backgroundColor: const Color(
                        0xFFFAF2E8,
                      ), // Soft orange/beige
                      label: 'Journal',
                      badgeText: '3 shared',
                      onTap: () {},
                    ),
                    _buildGridItem(
                      icon: Icons.check_box_outlined,
                      iconColor: AppColors.textDark,
                      backgroundColor: const Color(0xFFF3F0EC),
                      label: 'Task',
                      onTap: () {},
                    ),
                    _buildGridItem(
                      icon: Icons.image_outlined,
                      iconColor: AppColors.textDark,
                      backgroundColor: const Color(0xFFF3F0EC),
                      label: 'Photo',
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Grid Row 2
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildGridItem(
                      icon: Icons.insert_drive_file_outlined,
                      iconColor: AppColors.textDark,
                      backgroundColor: const Color(0xFFF3F0EC),
                      label: 'File',
                      onTap: () {},
                    ),
                    _buildGridItem(
                      icon: Icons.calendar_today_outlined,
                      iconColor: AppColors.textDark,
                      backgroundColor: const Color(0xFFF3F0EC),
                      label: 'Session',
                      onTap: () {},
                    ),
                    _buildGridItem(
                      icon: Icons.shield_outlined,
                      iconColor: AppColors.textDark,
                      backgroundColor: const Color(0xFFF3F0EC),
                      label: 'Safety plan',
                      onTap: () {},
                    ),
                    _buildGridItem(
                      icon: Icons.wb_sunny_outlined,
                      iconColor: const Color(0xFF152376),
                      backgroundColor: const Color(0xFFEFF3F8),
                      label: 'Ask AI',
                      badgeText: 'Care plan',
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Warning Footer Banner
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F4F2), // Soft warm grey
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.textLight,
                        size: 15,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Anything you attach is added to your shared timeline with Dr. Iyer.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 14, right: 14, top: 12, bottom: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E2DE), width: 1.0)),
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Left Add (+) Button
            GestureDetector(
              onTap: _showAttachmentOptions,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F0EC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.add,
                  color: AppColors.textDark,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Center Message Input Field
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F0EC),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: TextField(
                  controller: _controller,
                  maxLines: 5,
                  minLines: 1,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: AppColors.textDark,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Message Dr. Iyer...',
                    hintStyle: TextStyle(
                      fontSize: 14,
                      color: AppColors.textLight,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 11),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Right Mic or Send Button
            GestureDetector(
              onTap: _isTyping ? _submitMessage : widget.onShareVoiceNote,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _isTyping
                      ? AppColors.primary
                      : const Color(0xFFF3F0EC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _isTyping
                      ? Icons.arrow_upward_rounded
                      : Icons.mic_none_rounded,
                  color: _isTyping ? Colors.white : AppColors.textDark,
                  size: _isTyping ? 20 : 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
