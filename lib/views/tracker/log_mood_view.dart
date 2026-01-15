import 'package:fertility_tracker/controller/fertility_vm.dart';
import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/service/model/mood_log.dart';
import 'package:fertility_tracker/views/base.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class LogMoodView extends StatelessWidget {
  const LogMoodView({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseView<FertilityViewModel>(
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                color: Colors.black,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Log Mood',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                color: AppColors.inputSideColor.withOpacity(0.5),
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 16.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Date',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.darkText,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      _buildDatePickerField(context, model.selectedMoodDate, (
                        date,
                      ) {
                        model.selectedMoodDate = date;
                        model.notifyListeners();
                      }),
                      SizedBox(height: 24.h),
                      Text(
                        'How are you feeling today?',
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: AppColors.darkText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      _buildMoodGrid(model),
                      SizedBox(height: 30.h),
                      Text(
                        'Recent Moods',
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: AppColors.darkText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      _buildRecentMoodsList(model),
                      SizedBox(height: 30.h),
                      // Save button moved here
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: model.selectedMoods.isEmpty
                              ? null
                              : () async {
                                  await model.addMoodLog();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Moods logged successfully',
                                        ),
                                      ),
                                    );
                                    Navigator.pop(context);
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: model.selectedMoods.isEmpty
                                ? Colors.grey[300]
                                : AppColors.fertilebutton,
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Save',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: model.selectedMoods.isEmpty
                                  ? Colors.grey[600]
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDatePickerField(
    BuildContext context,
    DateTime date,
    Function(DateTime) onSelect,
  ) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
        );
        if (picked != null) {
          onSelect(picked);
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.fertilebutton.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat('MMM d, yyyy').format(date),
              style: TextStyle(color: AppColors.darkText, fontSize: 14.sp),
            ),
            Icon(Iconsax.calendar_1, color: AppColors.mutedText, size: 20.sp),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodGrid(FertilityViewModel model) {
    final moodData = [
      {'type': MoodType.happy, 'label': 'Happy', 'emoji': '😊'},
      {'type': MoodType.sad, 'label': 'Sad', 'emoji': '😢'},
      {'type': MoodType.anxious, 'label': 'Anxious', 'emoji': '😰'},
      {'type': MoodType.energetic, 'label': 'Energetic', 'emoji': '⚡'},
      {'type': MoodType.calm, 'label': 'Calm', 'emoji': '😌'},
      {'type': MoodType.irritable, 'label': 'Irritable', 'emoji': '😤'},
      {'type': MoodType.neutral, 'label': 'Neutral', 'emoji': '😐'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.3,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.w,
      ),
      itemCount: moodData.length,
      itemBuilder: (context, index) {
        final data = moodData[index];
        return _buildMoodCard(
          context,
          model,
          data['type'] as MoodType,
          data['label'] as String,
          data['emoji'] as String,
        );
      },
    );
  }

  Widget _buildMoodCard(
    BuildContext context,
    FertilityViewModel model,
    MoodType type,
    String label,
    String emoji,
  ) {
    final isSelected = model.selectedMoods.contains(type);

    return GestureDetector(
      onTap: () => model.toggleMood(type),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected
                ? AppColors.fertilebutton
                : AppColors.inputSideColor.withOpacity(0.5),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected)
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: EdgeInsets.all(8.w),
                  child: Icon(
                    Icons.check_circle,
                    color: AppColors.fertilebutton,
                    size: 20.sp,
                  ),
                ),
              ),
            Text(emoji, style: TextStyle(fontSize: 32.sp)),
            SizedBox(height: 8.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.darkText,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentMoodsList(FertilityViewModel model) {
    if (model.moodLogs.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20.h),
          child: Text(
            "No moods logged recently",
            style: TextStyle(color: AppColors.mutedText),
          ),
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: model.moodLogs.take(10).length,
      separatorBuilder: (c, i) => SizedBox(height: 12.h),
      itemBuilder: (context, index) {
        final log = model.moodLogs[index];

        // Get emoji for first mood
        String emoji = '😐';
        if (log.moods.isNotEmpty) {
          switch (log.moods.first) {
            case MoodType.happy:
              emoji = '😊';
              break;
            case MoodType.sad:
              emoji = '😢';
              break;
            case MoodType.anxious:
              emoji = '😰';
              break;
            case MoodType.energetic:
              emoji = '⚡';
              break;
            case MoodType.calm:
              emoji = '😌';
              break;
            case MoodType.irritable:
              emoji = '😤';
              break;
            case MoodType.neutral:
              emoji = '😐';
              break;
          }
        }

        final moodNames = log.moods
            .map(
              (m) => m.name.substring(0, 1).toUpperCase() + m.name.substring(1),
            )
            .join(', ');

        return Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: AppColors.inputSideColor.withOpacity(0.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: AppColors.fertilebutton.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: Text(emoji, style: TextStyle(fontSize: 24.sp)),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      moodNames,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                        color: AppColors.darkText,
                      ),
                    ),
                    Text(
                      DateFormat('MMM d, yyyy').format(log.date),
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => model.deleteMoodLog(log.id!),
                icon: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: Color(0xffFF6161),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(Iconsax.trash, color: Colors.white, size: 20.sp),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
