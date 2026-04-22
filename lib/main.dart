import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const WorkerFinderApp());
}

class WorkerFinderApp extends StatelessWidget {
  const WorkerFinderApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Worker Finder',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.dark,
      ),
      home: const LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  final List<User> users = [];
  final List<Worker> workers = [];
  final List<WorkRequest> workRequests = [];
  final List<AppNotification> notifications = [];
  User? currentUser;

  void addUser(User user) => users.add(user);
  void addWorker(Worker worker) => workers.add(worker);
  void addWorkRequest(WorkRequest request) => workRequests.add(request);
  void addNotification(AppNotification notification) =>
      notifications.add(notification);

  List<Worker> searchWorkers(String workType, String location) {
    return workers.where((w) {
      bool matchesType = workType.isEmpty ||
          w.workType.toLowerCase().contains(workType.toLowerCase());
      bool matchesLocation = location.isEmpty ||
          w.location.toLowerCase().contains(location.toLowerCase());
      return matchesType && matchesLocation;
    }).toList();
  }

  List<AppNotification> getUserNotifications(String userId) {
    return notifications.where((n) => n.userId == userId).toList();
  }
}

class User {
  String id;
  String name;
  String email;
  String password;
  String accountType;
  String? phone;
  String? profileImage;
  List<String> blockedUsers;
  double rating;
  int ratingCount;
  Map<String, dynamic> settings;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.accountType,
    this.phone,
    this.profileImage,
    List<String>? blockedUsers,
    this.rating = 0.0,
    this.ratingCount = 0,
    Map<String, dynamic>? settings,
  })  : blockedUsers = blockedUsers ?? [],
        settings = settings ??
            {
              'notifications': true,
              'language': 'English',
              'theme': 'light',
              'webPermissions': true,
            };
}

class Worker {
  String id;
  String userId;
  String name;
  String workType;
  String description;
  String location;
  double latitude;
  double longitude;
  double hourlyRate;
  bool isAvailable;
  String? profileImage;

  Worker({
    required this.id,
    required this.userId,
    required this.name,
    required this.workType,
    required this.description,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.hourlyRate,
    this.isAvailable = true,
    this.profileImage,
  });
}

class WorkRequest {
  String id;
  String userId;
  String workerId;
  String status;
  DateTime createdAt;
  String? message;

  WorkRequest({
    required this.id,
    required this.userId,
    required this.workerId,
    this.status = 'pending',
    required this.createdAt,
    this.message,
  });
}

class AppNotification {
  String id;
  String userId;
  String title;
  String message;
  DateTime createdAt;
  bool isRead;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
  });
}

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _db = DatabaseService();

  @override
  void initState() {
    super.initState();
    _initializeDemoData();
  }

  void _initializeDemoData() {
    _db.addUser(User(
      id: '1',
      name: 'John Doe',
      email: 'user@test.com',
      password: 'password',
      accountType: 'user',
      phone: '+1234567890',
    ));
    _db.addUser(User(
      id: '2',
      name: 'Mike Smith',
      email: 'worker@test.com',
      password: 'password',
      accountType: 'worker',
      phone: '+1234567891',
      rating: 4.5,
      ratingCount: 20,
    ));

    _db.addWorker(Worker(
      id: '1',
      userId: '2',
      name: 'Mike Smith',
      workType: 'Plumber',
      description: 'Experienced plumber with 10 years of expertise',
      location: 'New York, NY',
      latitude: 40.7128,
      longitude: -74.0060,
      hourlyRate: 50.0,
    ));
    _db.addWorker(Worker(
      id: '2',
      userId: '3',
      name: 'Sarah Johnson',
      workType: 'Electrician',
      description: 'Licensed electrician, residential and commercial',
      location: 'New York, NY',
      latitude: 40.7580,
      longitude: -73.9855,
      hourlyRate: 60.0,
    ));
    _db.addWorker(Worker(
      id: '3',
      userId: '4',
      name: 'Tom Brown',
      workType: 'Carpenter',
      description: 'Custom furniture and home repairs',
      location: 'Brooklyn, NY',
      latitude: 40.6782,
      longitude: -73.9442,
      hourlyRate: 45.0,
    ));
  }

  void _login() {
    final email = _emailController.text;
    final password = _passwordController.text;
    final user = _db.users.firstWhere(
      (u) => u.email == email && u.password == password,
      orElse: () => User(
          id: '', name: '', email: '', password: '', accountType: ''),
    );

    if (user.id.isNotEmpty) {
      _db.currentUser = user;
      if (user.accountType == 'user') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const UserHomePage()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const WorkerHomePage()),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid credentials')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.work, size: 80, color: Colors.blue),
              const SizedBox(height: 20),
              const Text(
                'Worker Finder',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _login,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Login'),
              ),
              const SizedBox(height: 20),
              const Text('Demo accounts:'),
              const Text('User: user@test.com / password'),
              const Text('Worker: worker@test.com / password'),
            ],
          ),
        ),
      ),
    );
  }
}

class UserHomePage extends StatefulWidget {
  const UserHomePage({Key? key}) : super(key: key);

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  final _db = DatabaseService();
  final _searchController = TextEditingController();
  final _locationController = TextEditingController();
  List<Worker> _searchResults = [];

  void _searchWorkers() {
    setState(() {
      _searchResults = _db.searchWorkers(
        _searchController.text,
        _locationController.text,
      );
    });
  }

  void _sendRequest(Worker worker) {
    final request = WorkRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: _db.currentUser!.id,
      workerId: worker.id,
      createdAt: DateTime.now(),
      message: 'New work request from ${_db.currentUser!.name}',
    );
    _db.addWorkRequest(request);
    _db.addNotification(AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: worker.userId,
      title: 'New Work Request',
      message: '${_db.currentUser!.name} sent you a work request',
      createdAt: DateTime.now(),
    ));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Request sent to ${worker.name}')),
    );
  }

  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const p = 0.017453292519943295;
    final a = 0.5 - cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Workers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsPage()),
              );
            },
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search by work type',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Location',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _searchWorkers,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Search'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _searchResults.isEmpty
                  ? const Center(child: Text('Search for workers'))
                  : ListView.builder(
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final worker = _searchResults[index];
                        final distance = _calculateDistance(
                          40.7128,
                          -74.0060,
                          worker.latitude,
                          worker.longitude,
                        );
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(worker.name[0]),
                            ),
                            title: Text(worker.name),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(worker.workType),
                                Text(
                                    '${worker.location} • ${distance.toStringAsFixed(1)} km away'),
                                Text('\$${worker.hourlyRate}/hr'),
                              ],
                            ),
                            trailing: ElevatedButton(
                              onPressed: () => _sendRequest(worker),
                              child: const Text('Request'),
                            ),
                            isThreeLine: true,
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

class WorkerHomePage extends StatefulWidget {
  const WorkerHomePage({Key? key}) : super(key: key);

  @override
  State<WorkerHomePage> createState() => _WorkerHomePageState();
}

class _WorkerHomePageState extends State<WorkerHomePage> {
  final _db = DatabaseService();

  List<WorkRequest> _getPendingRequests() {
    final worker = _db.workers.firstWhere(
      (w) => w.userId == _db.currentUser!.id,
      orElse: () => Worker(
        id: '',
        userId: '',
        name: '',
        workType: '',
        description: '',
        location: '',
        latitude: 0,
        longitude: 0,
        hourlyRate: 0,
      ),
    );
    return _db.workRequests
        .where((r) => r.workerId == worker.id && r.status == 'pending')
        .toList();
  }

  void _acceptRequest(WorkRequest request) {
    setState(() {
      request.status = 'accepted';
      _db.addNotification(AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: request.userId,
        title: 'Request Accepted',
        message: 'Your work request has been accepted',
        createdAt: DateTime.now(),
      ));
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Request accepted')),
    );
  }

  void _rejectRequest(WorkRequest request) {
    setState(() {
      request.status = 'rejected';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Request rejected')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingRequests = _getPendingRequests();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Work Requests'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsPage()),
              );
            },
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: pendingRequests.isEmpty
          ? const Center(child: Text('No pending requests'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: pendingRequests.length,
              itemBuilder: (context, index) {
                final request = pendingRequests[index];
                final user =
                    _db.users.firstWhere((u) => u.id == request.userId);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(request.message ?? 'Work request'),
                        Text(
                          'Requested: ${request.createdAt.toString().substring(0, 16)}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => _rejectRequest(request),
                              child: const Text('Reject'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () => _acceptRequest(request),
                              child: const Text('Accept'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService();
    final user = db.currentUser!;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(user.name),
            accountEmail: Text(user.email),
            currentAccountPicture: CircleAvatar(
              child: Text(user.name[0]),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Your Activity'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ActivityPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.palette),
            title: const Text('Theme'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: const Text('Switch Account'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () {
              db.currentUser = null;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Edit Profile'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EditProfilePage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Notifications'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.block),
            title: const Text('Blocked Users'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.star),
            title: const Text('Rating'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.no_accounts),
            title: const Text('Restricted Accounts'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Language'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.web),
            title: const Text('Website Permissions'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.account_box),
            title: const Text('Account Type'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.build),
            title: const Text('Tools'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.help),
            title: const Text('Help'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip),
            title: const Text('Privacy Centre'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('Account Status'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.payment),
            title: const Text('Payment Mode'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.credit_card),
            title: const Text('Payment Method'),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({Key? key}) : super(key: key);

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _db = DatabaseService();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final user = _db.currentUser!;
    _nameController = TextEditingController(text: user.name);
    _phoneController = TextEditingController(text: user.phone ?? '');
  }

  void _saveProfile() {
    final user = _db.currentUser!;
    user.name = _nameController.text;
    user.phone = _phoneController.text;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveProfile,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService();
    final notifications = db.getUserNotifications(db.currentUser!.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: notifications.isEmpty
          ? const Center(child: Text('No notifications'))
          : ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return ListTile(
                  leading: const Icon(Icons.notifications),
                  title: Text(notification.title),
                  subtitle: Text(notification.message),
                  trailing: Text(
                    notification.createdAt.toString().substring(0, 16),
                    style: const TextStyle(fontSize: 12),
                  ),
                );
              },
            ),
    );
  }
}

class ActivityPage extends StatelessWidget {
  const ActivityPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService();
    final user = db.currentUser!;

    List<WorkRequest> userRequests;
    if (user.accountType == 'user') {
      userRequests =
          db.workRequests.where((r) => r.userId == user.id).toList();
    } else {
      final worker = db.workers.firstWhere((w) => w.userId == user.id);
      userRequests =
          db.workRequests.where((r) => r.workerId == worker.id).toList();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Your Activity')),
      body: userRequests.isEmpty
          ? const Center(child: Text('No activity yet'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: userRequests.length,
              itemBuilder: (context, index) {
                final request = userRequests[index];
                return Card(
                  child: ListTile(
                    title: Text('Request #${request.id}'),
                    subtitle: Text('Status: ${request.status}'),
                    trailing: Text(
                      request.createdAt.toString().substring(0, 16),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                );
              },
            ),
    );
  }
}