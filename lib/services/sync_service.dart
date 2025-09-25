import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../api/api_service.dart';
import '../database/database_helper.dart';

class SyncService {
  final ApiService apiService;
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  // Constructor yang menerima ApiService
  SyncService({required this.apiService});

  Future<void> trySync() async {
    final connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult.contains(ConnectivityResult.none)) {
      print("Tidak ada koneksi, sinkronisasi dibatalkan.");
      return;
    }

    final pendingTrips = await _dbHelper.getPendingTrips();
    if (pendingTrips.isEmpty) {
      print("Tidak ada data untuk disinkronisasi.");
      return;
    }

    print("Memulai sinkronisasi untuk ${pendingTrips.length} perjalanan...");

    for (var trip in pendingTrips) {
      try {
        File? photo;
        if(trip['serverId'] == null && trip['startPhotoPath'] != null){
           photo = File(trip['startPhotoPath']);
        } else if (trip['serverId'] != null && trip['endPhotoPath'] != null) {
           photo = File(trip['endPhotoPath']);
        }

        if (photo == null) {
          print("Tidak ada foto untuk diupload pada trip ${trip['localId']}");
          continue;
        }

        final result = await apiService.syncTrip(trip, photo);

        if (result['success'] == true) {
          await _dbHelper.updateTripStatus(trip['localId'], result['data']['serverId']);
          print("Trip ${trip['localId']} berhasil disinkronisasi.");
        } else {
          print("Gagal sinkronisasi trip ${trip['localId']}: ${result['message']}");
        }
      } catch (e) {
        print("Error saat sinkronisasi trip ${trip['localId']}: $e");
      }
    }
     print("Proses sinkronisasi selesai.");
  }
}
