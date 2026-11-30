import 'package:flutter/material.dart';

class BreadcrumbItem {
  final String title;
  final String? path;
  final VoidCallback? onTap;

  const BreadcrumbItem({
    required this.title,
    this.path,
    this.onTap,
  });
}

class BreadcrumbsWidget extends StatelessWidget {
  final String currentPath;
  final List<BreadcrumbItem> items;

  const BreadcrumbsWidget({
    super.key,
    required this.currentPath,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      color: Colors.indigo.shade800,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < items.length; i++) ...[
              if (i > 0)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(Icons.chevron_right, size: 14, color: Colors.white70),
                ),
              if (i == items.length - 1)
                _buildActiveCrumb(context, items[i])
              else
                _buildNavigableCrumb(context, items[i]),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildNavigableCrumb(BuildContext context, BreadcrumbItem item) {
    return Semantics(
      button: true,
      label: "Volver a ${item.title}",
      child: InkWell(
        onTap: () {
          if (item.onTap != null) {
            item.onTap!();
          } else if (Navigator.canPop(context)) {
            Navigator.pop(context);
          } else if (item.path != null) {
            Navigator.pushReplacementNamed(context, item.path!);
          }
        },
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Text(
            item.title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
              decoration: TextDecoration.underline,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveCrumb(BuildContext context, BreadcrumbItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        item.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
