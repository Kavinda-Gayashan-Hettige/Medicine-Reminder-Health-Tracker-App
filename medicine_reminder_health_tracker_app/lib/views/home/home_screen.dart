import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../services/notification_service.dart';
import '../../core/constants.dart';
import '../medicine/add_medicine_screen.dart';
import '../medicine/medicine_list_screen.dart';
import '../health/health_tracker_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final DatabaseService _databaseService = DatabaseService();

  @override
  Widget build(BuildContext context) {
    final authService = context.read<AuthService>();
    final userId = authService.currentUser?.uid;

    if (userId == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.signOut();
            },
          ),
        ],
      ),
      body: _selectedIndex == 0
          ? HomeDashboard(userId: userId, databaseService: _databaseService)
          : _selectedIndex == 1
              ? MedicineListScreen(
                  userId: userId,
                  databaseService: _databaseService,
                )
              : HealthTrackerScreen(
                  userId: userId,
                  databaseService: _databaseService,
                ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.medication),
            label: 'Medicines',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Health',
          ),
        ],
      ),
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton(
              child: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddMedicineScreen(
                      userId: userId,
                      databaseService: _databaseService,
                    ),
                  ),
                );
              },
            )
          : _selectedIndex == 0
              ? FloatingActionButton(
                  child: const Icon(Icons.notifications_active),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);

                    await NotificationService.showInstantNotification(
                      id: 999,
                      title: 'Test Notification',
                      body: 'This is a test notification!',
                    );

                    await NotificationService.scheduleNotification(
                      id: 888,
                      title: 'Scheduled Test',
                      body: 'This notification was scheduled 10 seconds ago!',
                      scheduledTime: DateTime.now().add(
                        const Duration(seconds: 10),
                      ),
                    );

                    if (mounted) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Test notification sent! Check your notifications.',
                          ),
                        ),
                      );
                    }
                  },
                )
              : null,
    );
  }
}

class HomeDashboard extends StatelessWidget {
  final String userId;
  final DatabaseService databaseService;

  const HomeDashboard({
    super.key,
    required this.userId,
    required this.databaseService,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FutureBuilder<String>(
            future: context.read<AuthService>().getCurrentUserName(),
            builder: (context, snapshot) {
              final userName = snapshot.data ?? 'User';

              return Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.medication,
                        size: 48,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Hello, $userName',
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Track your medicines and health easily',
                        style: TextStyle(color: AppColors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Quick Stats',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          StreamBuilder(
            stream: databaseService.getActiveMedicines(userId),
            builder: (context, snapshot) {
              int activeCount = snapshot.hasData ? snapshot.data!.length : 0;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildStatCard(
                    context,
                    'Active Medicines',
                    activeCount.toString(),
                    Icons.medication,
                    AppColors.primary,
                  ),
                  _buildStatCard(
                    context,
                    'Health Records',
                    'Track daily',
                    Icons.favorite,
                    AppColors.secondary,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddMedicineScreen(
                    userId: userId,
                    databaseService: databaseService,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add New Medicine'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
