import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../database/database_helper.dart';
import '../services/sync_service.dart';
import '../utils/auth_manager.dart';
import 'login_screen.dart';
import 'new_trip_screen.dart'; 

class HomeScreen extends StatefulWidget {
  final ApiService apiService;
  const HomeScreen({super.key, required this.apiService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final SyncService _syncService;
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  User? _currentUser;
  List<Map<String, dynamic>> _trips = [];
  bool _isLoading = true;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    // Gunakan apiService yang dikirim dari halaman sebelumnya
    _syncService = SyncService(apiService: widget.apiService);
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() { _isLoading = true; });
    _currentUser = await AuthManager.getUser();
    await _refreshTripList();
    setState(() { _isLoading = false; });
    _runSync();
  }

  Future<void> _refreshTripList() async {
     final tripsFromDb = await _dbHelper.getAllTrips();
     setState(() { _trips = tripsFromDb; });
  }

  Future<void> _runSync() async {
    if (_isSyncing) return;
    setState(() { _isSyncing = true; });
    await _syncService.trySync();
    await _refreshTripList();
    if(mounted) {
      setState(() { _isSyncing = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sinkronisasi selesai.'), duration: Duration(seconds: 2))
      );
    }
  }

  void _logout() async {
    await AuthManager.logout();
    if(mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen())
      );
    }
  }

  void _startNewTrip() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => NewTripScreen(apiService: widget.apiService))
    ).then((_) => _refreshTripList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentUser?.fullName ?? 'Dashboard'),
        actions: [
          if (_isSyncing) const Padding(
            padding: EdgeInsets.only(right: 8.0),
            child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))),
          ),
          IconButton(icon: const Icon(Icons.sync), onPressed: _runSync, tooltip: 'Sinkronisasi Manual'),
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout, tooltip: 'Keluar'),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _trips.isEmpty 
              ? const Center(child: Text('Belum ada riwayat perjalanan.'))
              : RefreshIndicator(
                  onRefresh: _runSync,
                  child: ListView.builder(
                    itemCount: _trips.length,
                    itemBuilder: (context, index) {
                      final trip = _trips[index];
                      final isPending = trip['syncStatus'] == 'pending';
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        color: isPending ? Colors.yellow[100] : Colors.white,
                        child: ListTile(
                           leading: Icon(
                            isPending ? Icons.cloud_upload_outlined : Icons.cloud_done_outlined,
                            color: isPending ? Colors.orange : Colors.green,
                          ),
                          title: Text('Perjalanan: ${trip['startTime']}'),
                          subtitle: Text('KM Awal: ${trip['startKm']}'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                             ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Halaman detail belum diimplementasikan.'))
                              );
                          },
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _startNewTrip,
        tooltip: 'Mulai Perjalanan Baru',
        child: const Icon(Icons.add),
      ),
    );
  }
}