import 'package:flutter/material.dart';

class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadiusGeometry borderRadius;
  final bool isCircle;

  const SkeletonLoader({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    this.isCircle = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
      width: width,
      height: height,
      decoration: BoxDecoration(
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : borderRadius,
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFE0E0E0),
            Color(0xFFF5F5F5),
            Color(0xFFE0E0E0),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
    );
  }
}

class Shimmer extends StatefulWidget {
  final Widget child;

  const Shimmer({super.key, required this.child});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _gradientPosition;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    _gradientPosition = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.linear,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _gradientPosition,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(_gradientPosition.value, 0),
              end: Alignment(_gradientPosition.value + 1, 0),
              colors: const [
                Colors.transparent,
                Color.fromRGBO(255, 255, 255, 0.4),
                Colors.transparent,
              ],
              stops: const [0.0, 0.5, 1.0],
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcIn,
          child: widget.child,
        );
      },
      child: widget.child,
    );
  }
}

class HomeSkeleton extends StatelessWidget {
  final bool isElderMode;

  const HomeSkeleton({super.key, this.isElderMode = false});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isElderMode ? 20 : 16),
      child: Column(
        children: [
          _buildHeaderSkeleton(),
          SizedBox(height: isElderMode ? 24 : 16),
          _buildProgressSkeleton(),
          SizedBox(height: isElderMode ? 24 : 16),
          _buildTaskSectionSkeleton(),
          SizedBox(height: isElderMode ? 24 : 16),
          _buildQuickServiceSkeleton(),
          SizedBox(height: isElderMode ? 24 : 16),
          _buildTipSectionSkeleton(),
        ],
      ),
    );
  }

  Widget _buildHeaderSkeleton() {
    return Row(
      children: [
        SkeletonLoader(width: isElderMode ? 96 : 80, height: isElderMode ? 96 : 80, isCircle: true),
        SizedBox(width: isElderMode ? 20 : 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonLoader(width: 120, height: isElderMode ? 32 : 26),
              SizedBox(height: isElderMode ? 8 : 4),
              SkeletonLoader(width: 80, height: isElderMode ? 20 : 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSkeleton() {
    return Shimmer(
      child: Container(
        padding: EdgeInsets.all(isElderMode ? 24 : 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isElderMode ? 24 : 16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                SkeletonLoader(width: isElderMode ? 80 : 60, height: isElderMode ? 26 : 22),
                const Spacer(),
                SkeletonLoader(width: isElderMode ? 80 : 60, height: isElderMode ? 20 : 16),
              ],
            ),
            SizedBox(height: isElderMode ? 16 : 12),
            SkeletonLoader(width: double.infinity, height: isElderMode ? 12 : 8),
            SizedBox(height: isElderMode ? 16 : 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildProgressItemSkeleton(),
                _buildProgressItemSkeleton(),
                _buildProgressItemSkeleton(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressItemSkeleton() {
    return Column(
      children: [
        SkeletonLoader(width: isElderMode ? 40 : 32, height: isElderMode ? 40 : 32, isCircle: true),
        SizedBox(height: isElderMode ? 8 : 4),
        SkeletonLoader(width: isElderMode ? 60 : 48, height: isElderMode ? 16 : 12),
        SizedBox(height: isElderMode ? 4 : 2),
        SkeletonLoader(width: isElderMode ? 40 : 32, height: isElderMode ? 14 : 12),
      ],
    );
  }

  Widget _buildTaskSectionSkeleton() {
    return Column(
      children: [
        Row(
          children: [
            SkeletonLoader(width: isElderMode ? 100 : 80, height: isElderMode ? 26 : 22),
            const Spacer(),
            SkeletonLoader(width: isElderMode ? 60 : 48, height: isElderMode ? 20 : 16),
          ],
        ),
        SizedBox(height: isElderMode ? 16 : 12),
        ...List.generate(3, (_) => _buildTaskItemSkeleton()),
      ],
    );
  }

  Widget _buildTaskItemSkeleton() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isElderMode ? 12 : 8),
      child: Row(
        children: [
          SkeletonLoader(width: isElderMode ? 28 : 24, height: isElderMode ? 28 : 24, isCircle: true),
          SizedBox(width: isElderMode ? 16 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLoader(width: 150, height: isElderMode ? 22 : 18),
                SizedBox(height: isElderMode ? 4 : 2),
                SkeletonLoader(width: 80, height: isElderMode ? 16 : 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickServiceSkeleton() {
    return Column(
      children: [
        Row(
          children: [
            SkeletonLoader(width: isElderMode ? 100 : 80, height: isElderMode ? 26 : 22),
          ],
        ),
        SizedBox(height: isElderMode ? 16 : 12),
        SizedBox(
          height: isElderMode ? 160 : 120,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: List.generate(4, (_) => _buildServiceCardSkeleton()),
          ),
        ),
      ],
    );
  }

  Widget _buildServiceCardSkeleton() {
    return Padding(
      padding: EdgeInsets.only(right: isElderMode ? 16 : 12),
      child: Shimmer(
        child: Container(
          width: isElderMode ? 140 : 120,
          padding: EdgeInsets.all(isElderMode ? 16 : 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2)),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SkeletonLoader(width: isElderMode ? 40 : 32, height: isElderMode ? 40 : 32, isCircle: true),
              SizedBox(height: isElderMode ? 12 : 8),
              SkeletonLoader(width: 60, height: isElderMode ? 20 : 16),
              SizedBox(height: isElderMode ? 4 : 2),
              SkeletonLoader(width: 80, height: isElderMode ? 14 : 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipSectionSkeleton() {
    return Shimmer(
      child: Container(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                SkeletonLoader(width: isElderMode ? 40 : 32, height: isElderMode ? 40 : 32, isCircle: true),
                SizedBox(width: isElderMode ? 16 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonLoader(width: 100, height: isElderMode ? 22 : 18),
                      SizedBox(height: isElderMode ? 4 : 2),
                      SkeletonLoader(width: 150, height: isElderMode ? 16 : 12),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: isElderMode ? 16 : 12),
            SkeletonLoader(width: double.infinity, height: isElderMode ? 16 : 14),
            SizedBox(height: isElderMode ? 8 : 4),
            SkeletonLoader(width: double.infinity, height: isElderMode ? 16 : 14),
          ],
        ),
      ),
    );
  }
}
