import 'package:flutter/material.dart';
import '../models/app_info.dart';
import '../services/app_service.dart';
import '../theme/pixel_theme.dart';
import '../widgets/app_card.dart';
import 'app_detail_screen.dart';
import 'grouped_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  bool _isLoading = true;
  String? _error;
  List<AppInfo> _allApps = [];
  List<AppInfo> _filteredApps = [];

  bool _includeSystemApps = false;
  bool _isSearching = false;
  String _searchQuery = '';
  String _selectedFramework = 'All';

  final List<String> _frameworks = [
    'All',
    'Flutter',
    'React Native',
    'Xamarin',
    'Cordova/Ionic',
    'Unity',
    'Lynx',
    'Native',
    'Unknown',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadApps();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadApps() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final apps = await AppService.getInstalledApps(
        includeSystem: _includeSystemApps,
      );
      setState(() {
        _allApps = apps;
        _applyFilters();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _applyFilters() {
    _filteredApps = _allApps.where((app) {
      final matchesSearch =
          app.appName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          app.packageName.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesFramework =
          _selectedFramework == 'All' || app.framework == _selectedFramework;
      return matchesSearch && matchesFramework;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Search apps...',
                  hintStyle: TextStyle(color: Colors.white54),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                    _applyFilters();
                  });
                },
              )
            : const Text('🧬 AppDNA'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchQuery = '';
                  _applyFilters();
                }
              });
            },
            color: PixelTheme.primaryAccess,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadApps,
            color: PixelTheme.primaryAccess,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'LIST'),
            Tab(text: 'GROUPED'),
            Tab(text: 'STATS'),
          ],
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                PixelTheme.primaryAccess,
              ),
              strokeWidth: 4,
            ),
            const SizedBox(height: 16),
            Text(
              'SCANNING APPS...',
              style: Theme.of(context).textTheme.displaySmall,
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            Text(
              'ERROR: $_error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadApps,
              style: ElevatedButton.styleFrom(
                backgroundColor: PixelTheme.primaryAccess,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
              ),
              child: const Text(
                'RETRY',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _buildListView(),
        GroupedScreen(apps: _filteredApps),
        StatsScreen(apps: _filteredApps),
      ],
    );
  }

  Widget _buildListView() {
    return Column(
      children: [
        _buildControlsBar(),
        _buildFilterChips(),
        Expanded(
          child: _filteredApps.isEmpty
              ? const Center(child: Text('NO APPS FOUND'))
              : ListView.builder(
                  itemCount: _filteredApps.length,
                  itemBuilder: (context, index) {
                    final app = _filteredApps[index];
                    return AppCard(
                      app: app,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AppDetailScreen(app: app),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildControlsBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: PixelTheme.borderColor, width: 2),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                'SYSTEM APPS',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(width: 8),
              Switch(
                value: _includeSystemApps,
                onChanged: (value) {
                  setState(() {
                    _includeSystemApps = value;
                    _loadApps();
                  });
                },
                activeThumbColor: PixelTheme.primaryAccess,
                inactiveThumbColor: Colors.grey,
                activeTrackColor: PixelTheme.primaryAccess.withValues(
                  alpha: 0.5,
                ),
              ),
            ],
          ),
          Text(
            '${_filteredApps.length} APPS',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: PixelTheme.primaryAccess,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: _frameworks.map((framework) {
          final isSelected = _selectedFramework == framework;
          final color = framework == 'All'
              ? Colors.white
              : PixelTheme.getFrameworkColor(framework);

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedFramework = framework;
                  _applyFilters();
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withValues(alpha: 0.2)
                      : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? color : PixelTheme.borderColor,
                    width: 2,
                  ),
                ),
                child: Text(
                  framework.toUpperCase(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isSelected ? color : Colors.grey,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
