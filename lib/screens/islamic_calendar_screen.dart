import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../theme/app_tokens.dart';
import '../view_models/islamic_calendar_view_model.dart';
import '../models/islamic_event.dart';
import '../widgets/glass_card.dart';
import '../widgets/hijri_date_card.dart';
import '../widgets/month_navigation_bar.dart';
import '../widgets/calendar_grid.dart';
import '../widgets/date_info_footer.dart';
import '../constants/hijri_constants.dart';

class IslamicCalendarScreen extends StatefulWidget {
  const IslamicCalendarScreen({super.key});

  @override
  State<IslamicCalendarScreen> createState() => _IslamicCalendarScreenState();
}

class _IslamicCalendarScreenState extends State<IslamicCalendarScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _shareDate(IslamicCalendarViewModel vm) {
    final hijri = vm.showArabic ? vm.selectedDateInfoAr : vm.selectedDateInfoEn;
    final gregorian = vm.selectedGregorianInfo;
    final text = '$hijri\n$gregorian\n\n- RahamTv Islamic Calendar';
    SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'التقويم الهجري',
          style: GoogleFonts.amiri(
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, size: 22),
            onPressed: () {
              final vm = context.read<IslamicCalendarViewModel>();
              _shareDate(vm);
            },
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Consumer<IslamicCalendarViewModel>(
            builder: (context, vm, child) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final content = _buildContent(vm, constraints.maxWidth);
                  if (constraints.maxWidth > 900) {
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 800),
                        child: content,
                      ),
                    );
                  }
                  return content;
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(IslamicCalendarViewModel vm, double maxWidth) {
    final cs = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: () async {
        vm.selectToday();
      },
      color: cs.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(AppTokens.space16, AppTokens.space16, AppTokens.space16, MediaQuery.of(context).padding.bottom + 90),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HijriDateCard(
              dateArabic: vm.todayFormattedAr,
              dateEnglish: vm.todayFormattedEn,
              weekdayName: vm.showArabic
                  ? HijriConstants.weekdayNamesAr[vm.todayHijri.toGregorian().weekday % 7]
                  : HijriConstants.weekdayNamesEn[vm.todayHijri.toGregorian().weekday % 7],
              nextEvent: vm.nextEvent,
              showArabic: vm.showArabic,
              onToggleLocale: vm.toggleLocale,
            ),
            SizedBox(height: AppTokens.space16),
            MonthNavigationBar(
              monthName: vm.currentMonthName,
              year: vm.currentYear,
              showArabic: vm.showArabic,
              onPrevious: vm.previousMonth,
              onNext: vm.nextMonth,
              onTodayPressed: vm.selectToday,
            ),
            SizedBox(height: AppTokens.space16),
            CalendarGrid(
              days: vm.calendarDays,
              showArabic: vm.showArabic,
              onDayTap: (day) {
                if (!day.isEmpty && day.hijriDate != null) {
                  vm.selectDate(day.hijriDate!);
                }
              },
            ),
            SizedBox(height: AppTokens.space16),
            DateInfoFooter(
              hijriDateAr: vm.selectedDateInfoAr,
              hijriDateEn: vm.selectedDateInfoEn,
              gregorianDate: vm.selectedGregorianInfo,
              event: vm.selectedDate != null
                  ? vm.monthEvents.where((e) =>
                      e.hijriMonth == vm.selectedDate!.month &&
                      e.hijriDay == vm.selectedDate!.day).isNotEmpty
                      ? vm.monthEvents.firstWhere((e) =>
                          e.hijriMonth == vm.selectedDate!.month &&
                          e.hijriDay == vm.selectedDate!.day)
                      : null
                  : null,
              showArabic: vm.showArabic,
            ),
            SizedBox(height: AppTokens.space16),
            if (vm.monthEvents.isNotEmpty) _buildMonthEventsSection(vm),
            SizedBox(height: AppTokens.space32),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthEventsSection(IslamicCalendarViewModel vm) {
    final theme = Theme.of(context);

    return GlassCard(
      padding: const EdgeInsets.all(AppTokens.space20),
      borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusLg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFFFED65B),
                  borderRadius: const BorderRadius.all(Radius.circular(AppTokens.space2)),
                ),
              ),
              SizedBox(width: AppTokens.space8),
              Text(
                vm.showArabic ? 'أحداث الشهر' : 'This Month\'s Events',
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.textTheme.titleMedium?.color,
                ),
              ),
            ],
          ),
          SizedBox(height: AppTokens.space16),
          ...vm.monthEvents.map((event) => _buildEventItem(event, vm.showArabic)),
        ],
      ),
    );
  }

  Widget _buildEventItem(IslamicEvent event, bool showArabic) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: AppTokens.space12),
      padding: const EdgeInsets.all(AppTokens.space12),
      decoration: BoxDecoration(
        color: event.color.withValues(alpha: 0.05),
        borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
        border: Border.all(
          color: event.color.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: event.color.withValues(alpha: 0.15),
              borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
            ),
            child: Icon(
              event.icon,
              color: event.color,
              size: 22,
            ),
          ),
          SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showArabic ? event.titleAr : event.title,
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  showArabic
                      ? '${HijriConstants.toArabicNumeral(event.hijriDay)} ${HijriConstants.monthNamesAr[event.hijriMonth]}'
                      : '${event.hijriDay} ${HijriConstants.monthNamesEn[event.hijriMonth]}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: theme.textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ),
          if (event.isSpecial)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFED65B).withValues(alpha: 0.2),
                borderRadius: const BorderRadius.all(Radius.circular(8)),
              ),
              child: Text(
                showArabic ? 'مميز' : 'Special',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
