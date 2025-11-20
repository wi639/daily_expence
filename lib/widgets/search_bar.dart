import 'package:flutter/material.dart';

class CustomSearchBar extends StatefulWidget { // RENAMED
  final Function(String) onSearchChanged;
  final Function() onClearSearch;

  const CustomSearchBar({ // RENAMED
    super.key,
    required this.onSearchChanged,
    required this.onClearSearch,
  });

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState(); // RENAMED
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  final TextEditingController _controller = TextEditingController();
  bool _hasSearchText = false;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: isDarkMode ? Colors.grey[600]! : Colors.grey[300]!, // FIXED: Added !
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search,
            color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Search expenses...',
                hintStyle: TextStyle(
                  color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                ),
                border: InputBorder.none,
                isDense: true,
              ),
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black,
              ),
              onChanged: (value) {
                setState(() {
                  _hasSearchText = value.isNotEmpty;
                });
                widget.onSearchChanged(value);
              },
            ),
          ),
          if (_hasSearchText)
            IconButton(
              icon: Icon(
                Icons.clear,
                size: 20,
                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              ),
              onPressed: () {
                _controller.clear();
                setState(() {
                  _hasSearchText = false;
                });
                widget.onClearSearch();
              },
            ),
        ],
      ),
    );
  }
}