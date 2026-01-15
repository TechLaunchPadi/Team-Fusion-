import 'package:fertility_tracker/controller/fertility_vm.dart';
import 'package:fertility_tracker/provider/app_localization.dart';
import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/controller/auth_vm.dart';
import 'package:fertility_tracker/views/base.dart';
import 'package:fertility_tracker/views/tracker/calendar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fertility_tracker/screen/dashboard_view.dart';
import 'package:fertility_tracker/views/home/profile.dart';

class HomeScreen extends StatefulWidget {
  final AppLocalizations localizations;

  const HomeScreen({super.key, required this.localizations});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.localizations.addListener(_onLanguageChanged);
  }

  @override
  void dispose() {
    widget.localizations.removeListener(_onLanguageChanged);
    super.dispose();
  }

  void _onLanguageChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (widget.localizations.isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                widget.localizations.translate('translating'),
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return BaseView<FertilityViewModel>(
      builder: (context, fertilityModel, child) => BaseView<AuthViewModel>(
        builder: (context, authModel, child) {
          final screens = [
            DashboardView(localizations: widget.localizations),
            const CalendarView(),
            const Profile(),
          ];

          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            body: SafeArea(child: screens[_selectedIndex]),
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: BottomNavigationBar(
                currentIndex: _selectedIndex, // Simple mapping
                onTap: (index) => setState(() => _selectedIndex = index),
                selectedItemColor: const Color(0xFF6D597A),
                unselectedItemColor: AppColors.mutedText.withOpacity(0.5),
                backgroundColor: Colors.white,
                elevation: 0,
                type: BottomNavigationBarType.fixed,
                showSelectedLabels: true,
                showUnselectedLabels: true,
                selectedLabelStyle: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: TextStyle(fontSize: 12.sp),
                items: [
                  BottomNavigationBarItem(
                    icon: _buildNavIcon('assets/images/Home.png', 0),
                    label: 'Dashboard',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon('assets/images/calend.png', 1),
                    label: 'Calender',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon('assets/images/profile.png', 2),
                    label: 'Profile',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNavIcon(String assetName, int index) {
    bool isSelected = _selectedIndex == index;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFF6D597A).withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Image.asset(
        assetName,
        width: 24.w,
        height: 24.w,
        color: isSelected
            ? const Color(0xFF6D597A)
            : AppColors.mutedText.withOpacity(0.5),
      ),
    );
  }
}
