import 'dart:async';
import 'package:altroz/core/Utils/services/event_service/event_service.dart';
import 'package:altroz/core/Utils/services/holiday_service/holiday_service.dart';
import 'package:altroz/feature/Home/model/award.dart';
import 'package:altroz/feature/Home/model/birthday.dart';
import 'package:altroz/feature/Home/model/event.dart';
import 'package:altroz/feature/Home/model/work_anniversary.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../core/Theme/app_colors.dart';
import '../../../core/Utils/services/announcement_service/announcement_service.dart';
import '../../../core/Utils/services/award_service/award_service.dart';
import '../../../core/Utils/services/birthday_service/birthday_service.dart';
import '../../../core/Utils/services/work_anniversary_service/work_anniversary_service.dart';
import '../../Announcement/model/announcement_model.dart';
import '../model/holiday.dart';

class HomeUpNextSection extends StatefulWidget {
  const HomeUpNextSection({super.key});

  @override
  State<HomeUpNextSection> createState() => _HomeUpNextSectionState();
}

class _HomeUpNextSectionState extends State<HomeUpNextSection> {
  Holiday? upcomingHoliday;
  AnnouncementModel? upcomingAnnouncement;
  List<Event> upcomingEvents = [];
  List<Birthday> upcomingBirthdays = [];
  List<WorkAnniversary> upcomingAnniversaries = [];
  List<Award> upcomingAwards = [];

  bool isLoading = true;
  bool _isPopupOpen = false;

  // Controllers for sliding infinite loops
  final PageController _eventsPageController = PageController(initialPage: 1000);
  final PageController _birthdaysPageController = PageController(initialPage: 1000);
  final PageController _anniversariesPageController = PageController(initialPage: 1000);
  final PageController _awardsPageController = PageController(initialPage: 1000);

  // Audio Player for web-based sounds
  final AudioPlayer _audioPlayer = AudioPlayer();

  Timer? _autoSlideTimer;
  int _currentEventPage = 1000;
  int _currentBirthdayPage = 1000;
  int _currentAnniversaryPage = 1000;
  int _currentAwardsPage = 1000;

  static const int maxEventsToShow = 3;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    await Future.wait([
      _fetchUpcomingHoliday(),
      _fetchUpcomingEvents(),
      _fetchUpcomingAnnouncement(),
      _fetchUpcomingBirthdays(),
      _fetchUpcomingAnniversaries(),
      _fetchUpcomingAwards(),
    ]);

    // Start sliding the events after data loads
    _startAutoSlide();
  }

  // ============================================================
  // UPCOMING ANNOUNCEMENT API
  // ============================================================
  Future<void> _fetchUpcomingAnnouncement() async {
    try {
      final List<AnnouncementModel>? announcements = await AnnouncementService.getAnnouncements();
      if (!mounted) return;

      if (announcements != null && announcements.isNotEmpty) {
        setState(() {
          upcomingAnnouncement = announcements.first;
        });
      }
    } catch (e) {
      debugPrint('ANNOUNCEMENT API ERROR: $e');
    }
  }

  // ============================================================
  // UPCOMING EVENT API
  // ============================================================
  Future<void> _fetchUpcomingEvents() async {
    try {
      final List<Event>? events = await EventService.getUpcomingEvents();
      if (!mounted) return;
      final DateTime now = DateTime.now();

      if (events != null && events.isNotEmpty) {
        final List<Event> upcoming = events
            .where((event) => !event.endDate.isBefore(now))
            .toList();
        upcoming.sort((a, b) => a.startDate.compareTo(b.startDate));

        setState(() {
          upcomingEvents = upcoming.take(maxEventsToShow).toList();
        });
      }
    } catch (e) {
      debugPrint('EVENT API ERROR: $e');
    } finally {
      if (mounted) _checkLoadingComplete();
    }
  }

  // ============================================================
  // UPCOMING HOLIDAY API
  // ============================================================
  Future<void> _fetchUpcomingHoliday() async {
    try {
      final List<Holiday>? holidays = await HolidayService.getUpcomingHolidays();
      if (!mounted) return;
      final DateTime today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

      if (holidays != null && holidays.isNotEmpty) {
        final List<Holiday> upcoming = holidays
            .where((holiday) => holiday.isActive && !holiday.date.isBefore(today))
            .toList();
        upcoming.sort((a, b) => a.date.compareTo(b.date));

        setState(() {
          if (upcoming.isNotEmpty) upcomingHoliday = upcoming.first;
        });
      }
    } catch (e) {
      debugPrint('HOLIDAY API ERROR: $e');
    }
  }

  // ==============================================================
  // UPCOMING BIRTHDAY API
  // ===============================================================
  Future<void> _fetchUpcomingBirthdays() async {
    try {
      final List<Birthday>? birthdays = await BirthdayService.getUpcomingBirthdays();
      if (!mounted) return;

      if (birthdays != null && birthdays.isNotEmpty) {
        final DateTime today = DateTime.now();
        final List<Birthday> upcoming = birthdays
            .where((b) => b.birthdayDate.month == today.month && b.birthdayDate.year == today.year)
            .toList();
        upcoming.sort((a, b) => a.birthdayDate.compareTo(b.birthdayDate));

        setState(() => upcomingBirthdays = upcoming);
      }
    } catch (e) {
      debugPrint('BIRTHDAY API ERROR: $e');
    } finally {
      if (mounted) _checkLoadingComplete();
    }
  }

  // =================================================================
  // UPCOMING WORK ANNIVERSARIES API
  // =====================================================================
  Future<void> _fetchUpcomingAnniversaries() async{
    try {
      final List<WorkAnniversary>? anniversaries = await WorkAnniversaryService.getUpcomingAnniversaries();
      if (!mounted) return;

      if (anniversaries != null && anniversaries.isNotEmpty){
        final DateTime today = DateTime.now();
        final List<WorkAnniversary> upcoming = anniversaries
            .where((a) => a.anniversaryDate.month == today.month && a.anniversaryDate.year == today.year)
            .toList();
        upcoming.sort((a, b) => a.anniversaryDate.compareTo(b.anniversaryDate));

        setState(() => upcomingAnniversaries = upcoming );
      }
    } catch (e) {
      debugPrint('ANNIVERSARY ERROR: $e');
    } finally {
      if (mounted) _checkLoadingComplete();
    }
  }

  // =================================================================
  // UPCOMING AWARDS API
  // =====================================================================
  Future<void> _fetchUpcomingAwards() async {
    try {
      final List<Award>? awards = await AwardService.getUpcomingAwards();
      if (!mounted) return;

      if (awards != null && awards.isNotEmpty) {
        final DateTime today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
        final List<Award> upcoming = awards.where((a) => !a.date.isBefore(today)).toList();
        upcoming.sort((a, b) => a.date.compareTo(b.date));

        setState(() => upcomingAwards = upcoming);
      }
    } catch (e) {
      debugPrint('AWARD ERROR: $e');
    } finally {
      if (mounted) _checkLoadingComplete();
    }
  }

  void _checkLoadingComplete(){
    setState(() => isLoading = false);
  }

  // ============================================================
  // INFINITE AUTO SLIDER TIMER (3 Seconds)
  // ============================================================
  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      void slide(PageController controller, int currentPage, Function(int) updatePage) {
        if (controller.hasClients) {
          updatePage(currentPage + 1);
          controller.animateToPage(
            currentPage + 1,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
          );
        }
      }

      if (upcomingEvents.length > 1) slide(_eventsPageController, _currentEventPage, (p) => _currentEventPage = p);
      if (upcomingBirthdays.length > 1) slide(_birthdaysPageController, _currentBirthdayPage, (p) => _currentBirthdayPage = p);
      if (upcomingAnniversaries.length > 1) slide(_anniversariesPageController, _currentAnniversaryPage, (p) => _currentAnniversaryPage = p);
      if (upcomingAwards.length > 1) slide(_awardsPageController, _currentAwardsPage, (p) => _currentAwardsPage = p);
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _eventsPageController.dispose();
    _birthdaysPageController.dispose();
    _anniversariesPageController.dispose();
    _awardsPageController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  // ============================================================
  // GENERIC POPUP HANDLER
  // ============================================================
  Future<void> _showCelebrationPopup({
    required Widget content,
    required String openSoundUrl,
  }) async {
    if (_isPopupOpen) return;
    _isPopupOpen = true;

    try {
      await _audioPlayer.play(UrlSource(openSoundUrl));
    } catch (e) {
      debugPrint("Audio Error: $e");
    }

    Timer autoCloseTimer = Timer(const Duration(seconds: 3), () {
      if (_isPopupOpen && mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    });

    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) => const SizedBox(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curvedAnimation = CurvedAnimation(parent: animation, curve: Curves.elasticOut);
        return ScaleTransition(
          scale: curvedAnimation,
          child: FadeTransition(
            opacity: animation,
            child: Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: content,
            ),
          ),
        );
      },
    );

    autoCloseTimer.cancel();
    _isPopupOpen = false;

    if (mounted) {
      try {
        // Stream closing sound directly from the web
        await _audioPlayer.play(UrlSource('https://assets.mixkit.co/active_storage/sfx/166/166-preview.mp3'));
      } catch (e) {
        debugPrint("Audio Error: $e");
      }
    }
  }

  // ============================================================
  // DATE BOX
  // ============================================================
  Widget _dateBox({required DateTime date, required double scale}) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 14 * scale, horizontal: 16 * scale),
      decoration: BoxDecoration(
        color: AppColors.upNextDateBg,
        borderRadius: BorderRadius.circular(18 * scale),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat('MMM').format(date).toUpperCase(),
            style: TextStyle(fontSize: 12 * scale, fontWeight: FontWeight.w600, color: AppColors.textDark),
          ),
          Text(
            DateFormat('dd').format(date),
            style: TextStyle(fontSize: 20 * scale, fontWeight: FontWeight.bold, color: AppColors.textDark),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // UNIFIED FULL-WIDTH CARD
  // ============================================================
  Widget _buildUnifiedCard({
    required DateTime date,
    required String type,
    required String title,
    String? description,
    Color? descriptionColor,
    String? timeInfo,
    required double scale,
    bool hasBottomMargin = false,
    Widget? animatedIcon, // NEW: Animated icon integrated natively into the layout
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14 * scale),
      margin: EdgeInsets.only(bottom: hasBottomMargin ? 12 * scale : 0),
      decoration: BoxDecoration(
        color: AppColors.upNextCardBg,
        borderRadius: BorderRadius.circular(20 * scale),
      ),
      child: Row(
        children: [
          _dateBox(date: date, scale: scale),
          SizedBox(width: 12 * scale),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    if (animatedIcon != null) ...[
                      animatedIcon,
                      SizedBox(width: 4 * scale),
                    ],
                    Text(type, style: TextStyle(fontSize: 11 * scale, fontWeight: FontWeight.w600, color: AppColors.textGrey)),
                    if (timeInfo != null && timeInfo.isNotEmpty)
                      Text(' • $timeInfo', style: TextStyle(fontSize: 11 * scale, fontWeight: FontWeight.w600, color: AppColors.textGrey)),
                  ],
                ),
                SizedBox(height: 3 * scale),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15 * scale, fontWeight: FontWeight.w700, color: AppColors.textDark),
                ),
                if (description != null && description.isNotEmpty) ...[
                  SizedBox(height: 4 * scale),
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12 * scale,
                      color: descriptionColor ?? AppColors.textGrey,
                      fontWeight: descriptionColor != null ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BUILD METHOD
  // ============================================================
  @override
  Widget build(BuildContext context) {
    const designWidth = 402.0;
    final screenWidth = MediaQuery.of(context).size.width;
    final scale = (screenWidth / designWidth).clamp(0.85, 1.1);

    if (isLoading) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16 * scale),
        decoration: BoxDecoration(color: AppColors.upNextCardBg, borderRadius: BorderRadius.circular(20 * scale)),
        child: Center(
          child: SizedBox(width: 24 * scale, height: 24 * scale, child: const CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }

    if (upcomingHoliday == null && upcomingEvents.isEmpty && upcomingAnnouncement == null &&
        upcomingBirthdays.isEmpty && upcomingAnniversaries.isEmpty && upcomingAwards.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16 * scale),
        decoration: BoxDecoration(color: AppColors.upNextCardBg, borderRadius: BorderRadius.circular(20 * scale)),
        child: Text('No upcoming events or holidays', style: TextStyle(fontSize: 14 * scale, color: AppColors.textGrey)),
      );
    }

    final double sliderContainerHeight = 135 * scale;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (upcomingAnnouncement != null)
          GestureDetector(
            onTap: () => _showCelebrationPopup(
              content: _AnnouncementPopupContent(announcement: upcomingAnnouncement!, scale: scale),
              openSoundUrl: 'https://assets.mixkit.co/active_storage/sfx/2869/2869-preview.mp3', // Soft notification ping sound
            ),
            child: _buildUnifiedCard(
              date: upcomingAnnouncement!.date,
              type: 'Announcement',
              title: upcomingAnnouncement!.name,
              description: upcomingAnnouncement!.message,
              scale: scale,
              hasBottomMargin: upcomingHoliday != null || upcomingEvents.isNotEmpty || upcomingBirthdays.isNotEmpty || upcomingAnniversaries.isNotEmpty || upcomingAwards.isNotEmpty,
              animatedIcon: _AnimatedIcon(icon: Icons.campaign, color: Colors.blueAccent, scale: scale),
            ),
          ),
        if (upcomingHoliday != null)
          _buildUnifiedCard(
            date: upcomingHoliday!.date,
            type: 'Holiday',
            title: upcomingHoliday!.name,
            description: upcomingHoliday!.description,
            scale: scale,
            hasBottomMargin: upcomingEvents.isNotEmpty || upcomingBirthdays.isNotEmpty || upcomingAnniversaries.isNotEmpty || upcomingAwards.isNotEmpty,
          ),

        // EVENTS
        if (upcomingEvents.isNotEmpty)
          Container(
            height: sliderContainerHeight,
            margin: EdgeInsets.only(bottom: (upcomingBirthdays.isNotEmpty || upcomingAnniversaries.isNotEmpty || upcomingAwards.isNotEmpty) ? 12 * scale : 0),
            child: PageView.builder(
              controller: _eventsPageController,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (index) => _currentEventPage = index,
              itemBuilder: (context, index) {
                final actualIndex = index % upcomingEvents.length;
                final event = upcomingEvents[actualIndex];
                return _buildUnifiedCard(
                  date: event.startDate,
                  type: 'Event',
                  title: event.name,
                  description: event.description,
                  timeInfo: DateFormat('h:mm a').format(event.startDate),
                  scale: scale,
                );
              },
            ),
          ),

        // BIRTHDAYS
        if (upcomingBirthdays.isNotEmpty)
          Container(
            height: sliderContainerHeight,
            margin: EdgeInsets.only(bottom: (upcomingAnniversaries.isNotEmpty || upcomingAwards.isNotEmpty) ? 12 * scale : 0),
            child: PageView.builder(
              controller: _birthdaysPageController,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (index) => _currentBirthdayPage = index,
              itemBuilder: (context, index) {
                final actualIndex = index % upcomingBirthdays.length;
                final birthday = upcomingBirthdays[actualIndex];

                final bool isToday = birthday.birthdayDate.year == DateTime.now().year &&
                    birthday.birthdayDate.month == DateTime.now().month &&
                    birthday.birthdayDate.day == DateTime.now().day;

                // Only show popup, sound, and animated icon if the birthday is TODAY
                if (isToday) {
                  return GestureDetector(
                    onTap: () => _showCelebrationPopup(
                      content: _BirthdayPopupContent(birthday: birthday, scale: scale),
                      openSoundUrl: 'https://assets.mixkit.co/active_storage/sfx/437/437-preview.mp3',
                    ),
                    child: _buildUnifiedCard(
                      date: birthday.birthdayDate,
                      type: 'Birthday',
                      title: birthday.employeeName,
                      description: 'Wish ${birthday.employeeName} a very Happy Birthday! 🎉',
                      descriptionColor: Colors.indigo,
                      scale: scale,
                      animatedIcon: _AnimatedIcon(icon: Icons.cake, color: Colors.pinkAccent, scale: scale),
                    ),
                  );
                } else {
                  return _buildUnifiedCard(
                    date: birthday.birthdayDate,
                    type: 'Birthday',
                    title: birthday.employeeName,
                    description: 'Upcoming Birthday',
                    scale: scale,
                  );
                }
              },
            ),
          ),

        // WORK ANNIVERSARIES (Data only, no sound, no popup)
        if (upcomingAnniversaries.isNotEmpty)
          Container(
            height: sliderContainerHeight,
            margin: EdgeInsets.only(bottom: upcomingAwards.isNotEmpty ? 12 * scale : 0),
            child: PageView.builder(
              controller: _anniversariesPageController,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (index) => _currentAnniversaryPage = index,
              itemBuilder: (context, index) {
                final actualIndex = index % upcomingAnniversaries.length;
                final anniversary = upcomingAnniversaries[actualIndex];
                final bool isToday = anniversary.anniversaryDate.year == DateTime.now().year &&
                    anniversary.anniversaryDate.month == DateTime.now().month &&
                    anniversary.anniversaryDate.day == DateTime.now().day;

                return _buildUnifiedCard(
                  date: anniversary.anniversaryDate,
                  type: 'Work Anniversary',
                  title: anniversary.employeeName,
                  description: isToday ? 'Happy ${anniversary.yearsCompleted} Year Anniversary! 🎉' : '${anniversary.yearsCompleted} Years Completed 🎊',
                  descriptionColor: isToday ? Colors.teal : null,
                  scale: scale,
                );
              },
            ),
          ),

        // AWARDS (Sound and Popup)
        if (upcomingAwards.isNotEmpty)
          SizedBox(
            height: sliderContainerHeight,
            child: PageView.builder(
              controller: _awardsPageController,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (index) => _currentAwardsPage = index,
              itemBuilder: (context, index) {
                final actualIndex = index % upcomingAwards.length;
                final award = upcomingAwards[actualIndex];

                return GestureDetector(
                  onTap: () => _showCelebrationPopup(
                    content: _AwardPopupContent(award: award, scale: scale),
                    openSoundUrl: 'https://assets.mixkit.co/active_storage/sfx/2865/2865-preview.mp3', // Success tone
                  ),
                  child: _buildUnifiedCard(
                    date: award.date,
                    type: 'Award',
                    title: award.awardeeName,
                    description: award.awardName,
                    descriptionColor: Colors.deepPurple,
                    scale: scale,
                    animatedIcon: _AnimatedIcon(icon: Icons.emoji_events, color: Colors.amber, scale: scale),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

// ============================================================
// STANDALONE ANIMATED ICON WIDGET (Replaces Card Wrapper)
// ============================================================
class _AnimatedIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  final double scale;

  const _AnimatedIcon({required this.icon, required this.color, required this.scale});

  @override
  State<_AnimatedIcon> createState() => _AnimatedIconState();
}

class _AnimatedIconState extends State<_AnimatedIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.9, end: 1.15).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _animation,
      child: Icon(widget.icon, color: widget.color, size: 16 * widget.scale),
    );
  }
}

// ============================================================
// POPUP DIALOG CONTENTS
// ============================================================

class _BirthdayPopupContent extends StatelessWidget {
  final Birthday birthday;
  final double scale;

  const _BirthdayPopupContent({required this.birthday, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24 * scale),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24 * scale),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 5))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: InkWell(onTap: () => Navigator.of(context).pop(), child: Icon(Icons.close, color: Colors.grey, size: 24 * scale)),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (context, value, child) => Transform.scale(
              scale: value,
              child: Icon(Icons.cake, color: Colors.pinkAccent, size: 80 * scale),
            ),
          ),
          SizedBox(height: 16 * scale),
          Text("HAPPY BIRTHDAY!", style: TextStyle(fontSize: 20 * scale, fontWeight: FontWeight.w900, color: Colors.pink, letterSpacing: 1.2)),
          SizedBox(height: 8 * scale),
          Text(birthday.employeeName, textAlign: TextAlign.center, style: TextStyle(fontSize: 18 * scale, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          SizedBox(height: 12 * scale),
          Text("Wishing you a fantastic day!", style: TextStyle(fontSize: 14 * scale, fontWeight: FontWeight.w600, color: AppColors.textGrey)),
        ],
      ),
    );
  }
}

class _AnnouncementPopupContent extends StatelessWidget {
  final AnnouncementModel announcement;
  final double scale;

  const _AnnouncementPopupContent({required this.announcement, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24 * scale),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24 * scale),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 5))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: InkWell(onTap: () => Navigator.of(context).pop(), child: Icon(Icons.close, color: Colors.grey, size: 24 * scale)),
          ),
          TweenAnimationBuilder(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (context, value, child) => Transform.scale(
              scale: value,
              child: Icon(Icons.campaign, color: Colors.blueAccent, size: 80 * scale),
            ),
          ),
          SizedBox(height: 16 * scale),
          Text("ANNOUNCEMENT", style: TextStyle(fontSize: 20 * scale, fontWeight: FontWeight.w900, color: Colors.blueAccent, letterSpacing: 1.2)),
          SizedBox(height: 8 * scale),
          Text(announcement.name, textAlign: TextAlign.center, style: TextStyle(fontSize: 18 * scale, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          SizedBox(height: 12 * scale),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16 * scale, vertical: 12 * scale),
            decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(12 * scale)),
            child: Text(
              announcement.message ?? 'No details provided.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14 * scale, fontWeight: FontWeight.w500, color: Colors.blue.shade900),
            ),
          ),
          SizedBox(height: 16 * scale),
          Text(DateFormat('MMM dd, yyyy').format(announcement.date), style: TextStyle(fontSize: 12 * scale, fontWeight: FontWeight.normal, color: AppColors.textGrey))
        ],
      ),
    );
  }
}

class _AwardPopupContent extends StatelessWidget {
  final Award award;
  final double scale;

  const _AwardPopupContent({required this.award, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24 * scale),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24 * scale),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 5))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: InkWell(onTap: () => Navigator.of(context).pop(), child: Icon(Icons.close, color: Colors.grey, size: 24 * scale)),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (context, value, child) => Transform.scale(
              scale: value,
              child: Icon(Icons.emoji_events, color: Colors.amber, size: 80 * scale),
            ),
          ),
          SizedBox(height: 16 * scale),
          Text("CONGRATULATIONS", style: TextStyle(fontSize: 20 * scale, fontWeight: FontWeight.w900, color: Colors.deepPurple, letterSpacing: 1.2)),
          SizedBox(height: 8 * scale),
          Text(award.awardeeName, textAlign: TextAlign.center, style: TextStyle(fontSize: 18 * scale, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          SizedBox(height: 12 * scale),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16 * scale, vertical: 8 * scale),
            decoration: BoxDecoration(color: Colors.amber.withOpacity(0.2), borderRadius: BorderRadius.circular(12 * scale)),
            child: Text(award.awardName, textAlign: TextAlign.center, style: TextStyle(fontSize: 14 * scale, fontWeight: FontWeight.w700, color: Colors.amber.shade900)),
          ),
          SizedBox(height: 16 * scale),
          Text("Award Achievement", style: TextStyle(fontSize: 12 * scale, fontWeight: FontWeight.w600, color: AppColors.textGrey)),
          SizedBox(height: 4 * scale),
          Text(DateFormat('MMMM dd, yyyy').format(award.date), style: TextStyle(fontSize: 12 * scale, fontWeight: FontWeight.normal, color: AppColors.textGrey)),
        ],
      ),
    );
  }
}