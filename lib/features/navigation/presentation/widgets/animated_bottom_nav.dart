import 'package:flutter/material.dart';

class AnimatedBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  final Color barColor;
  final Color shadowColor;
  final Gradient bubbleGradient;
  final Color? fallbackBubbleColor;

  final Color bubbleShadowColor;

  final Color selectedIconColor;
  final Color unselectedIconColor;

  final Color labelColor;

  const AnimatedBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.barColor,
    required this.shadowColor,

    required this.bubbleGradient,

    this.fallbackBubbleColor,

    required this.bubbleShadowColor,
    required this.selectedIconColor,
    required this.unselectedIconColor,
    required this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    final items = const <_NavItemData>[
      _NavItemData(icon: Icons.home_rounded, label: 'Home'),
      _NavItemData(icon: Icons.grid_view_rounded, label: 'Books'),
      _NavItemData(icon: Icons.menu_book_rounded, label: 'Courses'),
      _NavItemData(icon: Icons.ondemand_video_rounded, label: 'Videos'),
      _NavItemData(icon: Icons.person_rounded, label: 'Profile'),
    ];

    const barH = 66.0;
    const bubbleSize = 44.0;
    const bubbleLift = 14.0;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: LayoutBuilder(
          builder: (context, c) {
            final totalW = c.maxWidth;
            final itemW = totalW / items.length;

           
            final centerX = (currentIndex + 0.2) * itemW;

            return SizedBox(
              height: barH + 16,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      height: barH,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: shadowColor,
                            blurRadius: 18,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        children: List.generate(items.length, (i) {
                          final selected = i == currentIndex;
                          return Expanded(
                            child: InkWell(
                              onTap: () => onTap(i),
                              borderRadius: BorderRadius.circular(22),
                              child: const Padding(
                                padding: EdgeInsets.only(top: 10, bottom: 10),
                                child: SizedBox.shrink(),
                              ),
                            ),
                          );
                        }).map((w) {
                          final i = (items.indexWhere((_) => false)); 
                          return w;
                        }).toList(),
                      ),
                    ),
                  ),

                 
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SizedBox(
                      height: barH,
                      child: Row(
                        children: List.generate(items.length, (i) {
                          final selected = i == currentIndex;
                          return Expanded(
                            child: InkWell(
                              onTap: () => onTap(i),
                              borderRadius: BorderRadius.circular(22),
                              child: Padding(
                                padding: const EdgeInsets.only(top: 10, bottom: 10),
                                child: Icon(
                                  items[i].icon,
                                  size: 24,
                                  color: selected ? Colors.transparent : unselectedIconColor,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),

                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    left: centerX - (bubbleSize / 2),
                    bottom: (barH - bubbleSize) / 2 + bubbleLift,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: bubbleSize,
                          height: bubbleSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,

                           
                            gradient: bubbleGradient,

                            color: fallbackBubbleColor,

                            boxShadow: [
                              BoxShadow(
                                color: bubbleShadowColor,
                                blurRadius: 0,
                                spreadRadius: 0,
                                offset: Offset.zero,
                              ),
                            ],
                          ),
                          child: Icon(
                            items[currentIndex].icon,
                            color: selectedIconColor,
                            size: 22,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: bubbleSize + 40,
                          child: Text(
                            items[currentIndex].label,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: labelColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NavItemData {
  final IconData icon;
  final String label;
  const _NavItemData({required this.icon, required this.label});
}
