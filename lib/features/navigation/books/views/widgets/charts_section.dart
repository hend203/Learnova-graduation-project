import 'package:flutter/material.dart';
 
class ChartsSection extends StatelessWidget {
  const ChartsSection({super.key});
 
  static const _charts = [
    _ChartItem(label: 'Top\nTrending 20', icon: Icons.trending_up),
    _ChartItem(label: 'New\nRelease 20', icon: Icons.new_releases_outlined),
    _ChartItem(label: 'Top\nArtist 20', icon: Icons.person_outline),
  ];
 
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
          child: Text(
            'Charts',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _charts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) =>
                _ChartCard(item: _charts[index]),
          ),
        ),
      ],
    );
  }
}
 
class _ChartItem {
  final String label;
  final IconData icon;
  const _ChartItem({required this.label, required this.icon});
}
 
class _ChartCard extends StatelessWidget {
  final _ChartItem item;
 
  const _ChartCard({required this.item});
 
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 130,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white12),
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(item.icon, color: Colors.white70, size: 28),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                item.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}