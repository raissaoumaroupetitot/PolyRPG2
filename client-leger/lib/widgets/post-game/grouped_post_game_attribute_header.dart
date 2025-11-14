import 'package:flutter/material.dart';
import 'package:client_leger/models/post_game_attribute.dart';

class GroupedPostGameAttributeHeader extends StatefulWidget {
  final PostGameAttribute attribute;
  final Map<String, SortOrder> sortOrders;
  final Function(String) onSort;
  final VoidCallback onSelect;

  const GroupedPostGameAttributeHeader({
    Key? key,
    required this.attribute,
    required this.sortOrders,
    required this.onSort,
    required this.onSelect,
  }) : super(key: key);

  @override
  State<GroupedPostGameAttributeHeader> createState() =>
      _GroupedPostGameAttributeHeaderState();
}

class _GroupedPostGameAttributeHeaderState
    extends State<GroupedPostGameAttributeHeader> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final groupKeys = widget.attribute.groupKeys ?? [];

    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: Container(
        height: 80,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: groupKeys.map((key) {
                final sortOrder = widget.sortOrders[key] ?? SortOrder.unsorted;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2),
                  child: GestureDetector(
                    onTap: () => widget.onSort(key),
                    child: _buildMiniSortIcon(sortOrder),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 4),
            Text(
              widget.attribute.displayText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isHovered ? Color(0xFFfff990) : Colors.white,
                fontSize: isHovered ? 12.5 : 11.2,
                fontFamily: 'Papyrus',
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniSortIcon(SortOrder sortOrder) {
    IconData icon;
    switch (sortOrder) {
      case SortOrder.ascending:
        icon = Icons.arrow_upward;
        break;
      case SortOrder.descending:
        icon = Icons.arrow_downward;
        break;
      case SortOrder.unsorted:
      default:
        icon = Icons.unfold_more;
        break;
    }
    return Icon(icon, color: Colors.white70, size: 24);
  }
}