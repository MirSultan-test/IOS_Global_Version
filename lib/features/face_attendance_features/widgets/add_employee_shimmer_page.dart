import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class AddEmployeeShimmerPage extends StatelessWidget {
  final bool isUpdate;

  const AddEmployeeShimmerPage({
    Key? key,
    this.isUpdate = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildShimmerContainer(
                width: 150.h,
                height: 150.h,
                borderRadius: 75.h,
              ),
              SizedBox(width: 20.w),
              Row(
                children: [
                  _buildShimmerContainer(
                    width: 20.w,
                    height: 20.h,
                    borderRadius: 4,
                  ),
                  SizedBox(width: 10.w),
                  _buildShimmerText(
                    width: 100.w,
                    height: 20.h,
                  ),
                ],
              ),
            ],
          ),
      
           SizedBox(height: 20.h),
      
          // Form Fields
          _buildShimmerTextField("Full Name"),
          _buildShimmerTextField("Employee ID"),
          _buildShimmerDropdown("Department"),
          SizedBox(height: 5.h),
          _buildShimmerDropdown("Designation"),
          SizedBox(height: 20.h),
      
          // Joining Date Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildShimmerText(
                width: 80.w,
                height: 14.h,
              ),
              _buildShimmerContainer(
                width: 140.w,
                height: 40.h,
                borderRadius: 10,
              ),
            ],
          ),
          SizedBox(height: 20.h),
      
          _buildShimmerTextField("Address"),
          _buildShimmerDropdown("Employee Type"),
          _buildShimmerTextField("Contact Email"),
          _buildShimmerTextField("Contact Number"),
      
          // Pay Period Section
          _buildShimmerListTile(),
      
          // Salary Rules Section
          _buildShimmerListTile(),
      
          // Devices Dropdown
          _buildShimmerDropdown("Devices"),
      
          const SizedBox(height: 20),
      
          // Image Precision Dropdown
          _buildShimmerDropdown("Image Precision"),
      
          const SizedBox(height: 20),
      
          // Leader Checkbox
          Row(
            children: [
              _buildShimmerContainer(
                width: 20.w,
                height: 20.h,
                borderRadius: 4,
              ),
              SizedBox(width: 12.w),
              _buildShimmerText(
                width: 180.w,
                height: 14.h,
              ),
            ],
          ),
      
          SizedBox(height: 10.h),
      
          // SubAdmin Checkbox
          Row(
            children: [
              _buildShimmerContainer(
                width: 20.w,
                height: 20.h,
                borderRadius: 4,
              ),
              SizedBox(width: 12.w),
              _buildShimmerText(
                width: 200.w,
                height: 14.h,
              ),
            ],
          ),
      
          // Permissions Section (sometimes visible)
          SizedBox(height: 16.h),
          _buildShimmerPermissionsSection(),
      
          const SizedBox(height: 20),
      
          // Submit Button
          _buildShimmerContainer(
            width: double.infinity,
            height: 48.h,
            borderRadius: 6,
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerTextField(String label) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 9.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildShimmerText(
            width: label.length * 8.0.w,
            height: 14.h,
          ),
          const SizedBox(height: 5),
          _buildShimmerContainer(
            width: double.infinity,
            height: 45.h,
            borderRadius: 9,
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerDropdown(String label) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 9.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildShimmerText(
            width: label.length * 8.0.w,
            height: 14.h,
          ),
          const SizedBox(height: 5),
          _buildShimmerContainer(
            width: double.infinity,
            height: 45.h,
            borderRadius: 9,
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerListTile() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        children: [
          _buildShimmerContainer(
            width: 25.w,
            height: 25.h,
            borderRadius: 4,
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildShimmerText(
                  width: 100.w,
                  height: 14.h,
                ),
              ],
            ),
          ),
          _buildShimmerText(
            width: 80.w,
            height: 14.h,
          ),
          SizedBox(width: 8.w),
          _buildShimmerContainer(
            width: 15.w,
            height: 15.h,
            borderRadius: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerPermissionsSection() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildShimmerText(
            width: 80.w,
            height: 14.h,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              // Simulate permission chips
              for (int i = 0; i < 6; i++)
                _buildShimmerContainer(
                  width: (60 + (i * 10)).w,
                  height: 32.h,
                  borderRadius: 16,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerContainer({
    required double width,
    required double height,
    required double borderRadius,
  }) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }

  Widget _buildShimmerText({
    required double width,
    required double height,
  }) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}

// Usage example in your existing code:
// Replace the loading condition in your build method with:
/*
body: (isLoading) || provider.loading
    ? AddEmployeeShimmerPage(isUpdate: widget.employee != null)
    : SingleChildScrollView(
        // ... your existing form content
      ),
*/