import 'package:flutter/material.dart';

class DynamicWorkerHomeScreen extends StatefulWidget {
  const DynamicWorkerHomeScreen({super.key});

  @override
  State<DynamicWorkerHomeScreen> createState() => _DynamicWorkerHomeScreenState();
}

class _DynamicWorkerHomeScreenState extends State<DynamicWorkerHomeScreen> {
  bool isLoading = true;
  String selectedCategory = 'All';

  List<String> categories = ['All'];
  List<WorkerModel> allWorkers = [];
  List<WorkerModel> displayedWorkers = [];

  @override
  void initState() {
    super.initState();
    _fetchCombinedApiData();
  }

  Future<void> _fetchCombinedApiData() async {
    try {
      final results = await Future.wait([
        _fetchWorkerCategoriesApi(),
        _fetchWorkerProfilesApi(),
        _fetchWorkerStatusApi(),
      ]);

      final fetchedCategories = results[0] as List<String>;
      final rawWorkerProfiles = results[1] as List<Map<String, dynamic>>;
      final statusMap = results[2] as Map<String, bool>;

      List<WorkerModel> mergedWorkers = rawWorkerProfiles.map((json) {
        final id = json['id'];
        return WorkerModel(
          id: id,
          name: json['name'],
          role: json['role'],
          rating: (json['rating'] as num).toDouble(),
          ratePerHour: (json['rate'] as num).toDouble(),
          isOnline: statusMap[id] ?? false,
          accentColor: Color(json['colorHex']),
        );
      }).toList();

      setState(() {
        categories = ['All', ...fetchedCategories];
        allWorkers = mergedWorkers;
        displayedWorkers = List.from(mergedWorkers);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<List<String>> _fetchWorkerCategoriesApi() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return ['Plumbers', 'Electricians', 'Painters', 'Carpenters'];
  }

  Future<List<Map<String, dynamic>>> _fetchWorkerProfilesApi() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return [
      {'id': 'w1', 'name': 'Alex Rivera', 'role': 'Plumbers', 'rating': 4.9, 'rate': 45, 'colorHex': 0xFF2196F3},
      {'id': 'w2', 'name': 'Sarah Chen', 'role': 'Electricians', 'rating': 4.8, 'rate': 55, 'colorHex': 0xFFFF9800},
      {'id': 'w3', 'name': 'Marcus Vance', 'role': 'Painters', 'rating': 4.7, 'rate': 40, 'colorHex': 0xFFE91E63},
      {'id': 'w4', 'name': 'David Miller', 'role': 'Carpenters', 'rating': 4.9, 'rate': 60, 'colorHex': 0xFF4CAF50},
    ];
  }

  Future<Map<String, bool>> _fetchWorkerStatusApi() async {
    await Future.delayed(const Duration(milliseconds: 700));
    return {'w1': true, 'w2': false, 'w3': true, 'w4': true};
  }

  void _filterWorkers(String category) {
    setState(() {
      selectedCategory = category;
      if (category == 'All') {
        displayedWorkers = List.from(allWorkers);
      } else {
        displayedWorkers = allWorkers.where((w) => w.role == category).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Find Experts', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: isSelected,
                    label: Text(category),
                    selectedColor: Theme.of(context).primaryColor,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => _filterWorkers(category),
                  ),
                );
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Long press card to rearrange priority',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: displayedWorkers.length,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (oldIndex < newIndex) newIndex -= 1;
                  final item = displayedWorkers.removeAt(oldIndex);
                  displayedWorkers.insert(newIndex, item);
                });
              },
              itemBuilder: (context, index) {
                final worker = displayedWorkers[index];
                return Padding(
                  key: ValueKey(worker.id),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: WorkerCard(worker: worker),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class WorkerCard extends StatelessWidget {
  final WorkerModel worker;

  const WorkerCard({super.key, required this.worker});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: worker.accentColor.withOpacity(0.15),
                  child: Icon(Icons.person, color: worker.accentColor, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        worker.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        worker.role,
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '${worker.rating}',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                          const Spacer(),
                          Text(
                            '\$${worker.ratePerHour.toInt()}/h',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 14,
            right: 14,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: worker.isOnline ? Colors.green : Colors.grey[400],
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WorkerModel {
  final String id;
  final String name;
  final String role;
  final double rating;
  final double ratePerHour;
  final bool isOnline;
  final Color accentColor;

  WorkerModel({
    required this.id,
    required this.name,
    required this.role,
    required this.rating,
    required this.ratePerHour,
    required this.isOnline,
    required this.accentColor,
  });
}