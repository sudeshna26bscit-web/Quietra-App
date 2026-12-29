import 'package:flutter/material.dart';
import '../models/noise_log.dart';
import '../state/noise_log_store.dart';
import '../theme/quietra_theme.dart';
import '../widgets/noise_log_card.dart';

class LogsScreen extends StatefulWidget {
  const LogsScreen({
    super.key,
    required this.store,
    required this.onSelectLog,
  });

  final NoiseLogStore store;
  final ValueChanged<NoiseLog> onSelectLog;

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  final TextEditingController _searchController = TextEditingController();
  NoiseCategory? _selectedCategory;
  LogStatus? _selectedStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = widget.store.logs.where((log) {
      if (_selectedCategory != null && log.category != _selectedCategory) {
        return false;
      }
      if (_selectedStatus != null && log.status != _selectedStatus) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack =
            '${log.category.label} ${log.location} ${log.notes} ${log.context.label}'
                .toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: QuietraColors.background,
      appBar: AppBar(
        title: const Text('Noise Log'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(62),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search area, category, or note...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: QuietraColors.inkSubtle,
                ),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Category filter strip
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                ),
                ...NoiseCategory.values.map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(category.label),
                      selected: _selectedCategory == category,
                      onSelected: (selected) => setState(
                        () => _selectedCategory = selected ? category : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Status filter strip
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Any Status'),
                    selected: _selectedStatus == null,
                    onSelected: (_) => setState(() => _selectedStatus = null),
                  ),
                ),
                ...LogStatus.values.map(
                  (status) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(status.label),
                      selected: _selectedStatus == status,
                      onSelected: (selected) => setState(
                        () => _selectedStatus = selected ? status : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.filter_list_off_rounded,
                            size: 40,
                            color: QuietraColors.inkSubtle,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No matching logs',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: QuietraColors.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Try clearing a filter or searching with different keywords.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: QuietraColors.inkMuted,
                            ),
                          ),
                          if (_selectedCategory != null ||
                              _selectedStatus != null ||
                              query.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            TextButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _selectedCategory = null;
                                  _selectedStatus = null;
                                });
                              },
                              child: const Text('Reset filters'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final log = filtered[index];
                      return NoiseLogCard(
                        log: log,
                        onTap: () => widget.onSelectLog(log),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
