// lib/screens/pantry_screen.dart
import 'package:flutter/material.dart';
import '../models/pantry_item.dart';

class PantryScreen extends StatefulWidget {
  final List<PantryItem> items;

  const PantryScreen({super.key, required this.items});

  @override
  _PantryScreenState createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  String _searchQuery = '';
  bool _orderByExpiration = true;

  // Filtered and sorted items
  List<PantryItem> get _filteredItems {
    List<PantryItem> filtered = widget.items
        .where((item) =>
            item.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    if (_orderByExpiration) {
      filtered.sort((a, b) => a.expirationDate.compareTo(b.expirationDate));
    } else {
      filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }

    return filtered;
  }

  // 30-day progress calculation (0 = safe, 1 = near expiration)
  double _calculate30DayProgress(PantryItem item) {
    final daysLeft = item.expirationDate.difference(DateTime.now()).inDays;

    if (daysLeft >= 30) return 0.0; // empty bar for safe items
    if (daysLeft <= 1) return 1.0;  // full bar for almost expired

    return (30 - daysLeft) / 29;     // linear from 30 → 1 day
  }

  // Get color based on urgency
  Color _getProgressColor(double progress) {
    if (progress > 0.6) {
      return Colors.red; // urgent
    } else if (progress > 0.3) {
      return Colors.yellow; // getting close
    } else {
      return Colors.green; // safe
    }
  }

  @override
  Widget build(BuildContext context) {
    const double maxBarWidth = 60; // max width for the progress bar

    return Scaffold(
      appBar: AppBar(title: const Text('Pantry')),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            // Search + sort toggle
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Search',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(
                      _orderByExpiration ? Icons.calendar_today : Icons.sort_by_alpha),
                  tooltip: _orderByExpiration
                      ? 'Order by expiration'
                      : 'Order alphabetically',
                  onPressed: () {
                    setState(() {
                      _orderByExpiration = !_orderByExpiration;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Grid of items
            Expanded(
              child: GridView.builder(
                itemCount: _filteredItems.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.7,
                ),
                itemBuilder: (context, index) {
                  final item = _filteredItems[index];
                  final progress = _calculate30DayProgress(item);
                  final daysLeft =
                      item.expirationDate.difference(DateTime.now()).inDays;

                  return Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Image
                          Expanded(
                            child: item.imagePath != null
                                ? Image.asset(item.imagePath!, fit: BoxFit.cover)
                                : Container(
                                    color: Colors.grey[200],
                                    child: const Icon(
                                      Icons.fastfood,
                                      size: 40,
                                      color: Colors.grey,
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 4),
                          // Name
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          // Custom 30-day progress bar with variable width
                          Stack(
                            children: [
                              Container(
                                height: 8,
                                width: maxBarWidth,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              Container(
                                height: 8,
                                width: maxBarWidth * progress,
                                decoration: BoxDecoration(
                                  color: _getProgressColor(progress),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          // Days left
                          Text(
                            daysLeft >= 0 ? '$daysLeft days left' : 'Expired',
                            style: const TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}