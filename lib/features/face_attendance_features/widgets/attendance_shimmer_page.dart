import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class AttendanceShimmerPage extends StatelessWidget {
  final bool fromEmployee;

  const AttendanceShimmerPage({Key? key, this.fromEmployee = false}) : super(key: key);

  Widget _buildShimmerContainer({
    required double width,
    required double height,
    double borderRadius = 8.0,
    EdgeInsetsGeometry? margin,
  }) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }

  Widget _buildAttendanceCardShimmer() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildShimmerContainer(width: 24.w, height: 24.h, borderRadius: 4),
              _buildShimmerContainer(width: 40.w, height: 30.h, borderRadius: 6),
            ],
          ),
          SizedBox(height: 12.h),
          _buildShimmerContainer(width: 80.w, height: 14.h),
          SizedBox(height: 8.h),
          _buildShimmerContainer(width: 60.w, height: 12.h),
        ],
      ),
    );
  }

  Widget _buildLeaveSummaryItemShimmer() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildShimmerContainer(width: 150.w, height: 16.h),
          _buildShimmerContainer(width: 60.w, height: 16.h),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Section
              Row(
                children: [
                  // Profile Image
                  _buildShimmerContainer(
                    width: 80.w,
                    height: 120.h,
                    borderRadius: 40.w,
                  ),
                  SizedBox(width: 14.w),
                  // Name and ID
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildShimmerContainer(width: 50.w, height: 20.h),
                        SizedBox(height: 8.h),
                        _buildShimmerContainer(width: 40.w, height: 16.h),
                      ],
                    ),
                  ),
                  // Switch/Button Area
                  _buildShimmerContainer(width: 100.w, height: 40.h, borderRadius: 20),
                ],
              ),

              SizedBox(height: 50.h),

              // Attendance Overview Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildShimmerContainer(width: 160.w, height: 25.h),
                  _buildShimmerContainer(width: 140.w, height: 40.h, borderRadius: 10),
                ],
              ),

              SizedBox(height: 30.h),

              // Divider
              Container(
                height: 1,
                color: Colors.grey.withOpacity(0.1),
              ),

              SizedBox(height: 20.h),

              // Attendance Cards Grid
              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: 4,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16.w,
                  mainAxisSpacing: 16.h,
                  childAspectRatio: width < 430
                      ? 1.0
                      : (width < 801)
                      ? 1.1
                      : 1.3,
                ),
                itemBuilder: (context, index) {
                  return _buildAttendanceCardShimmer();
                },
              ),

              SizedBox(height: 20.h),

              // Leave Summary Header
              _buildShimmerContainer(width: 140.w, height: 18.h),

              SizedBox(height: 20.h),

              // Divider
              Container(
                height: 1,
                color: Colors.grey.withOpacity(0.1),
              ),

              SizedBox(height: 15.h),

              // Leave Summary Items
              Column(
                children: List.generate(3, (index) => _buildLeaveSummaryItemShimmer()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}