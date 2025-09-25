import 'package:dio/dio.dart';
import 'dart:io';

class ApiService {
  final String _baseUrl = "[https://tripmanager.infinityfree.me](https://tripmanager.infinityfree.me)";
  final Dio _dio = Dio();
  String? _token;

  // Fungsi untuk menyimpan token setelah login
  void setToken(String token) {
    _token = token;
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await _dio.post(
        '$_baseUrl/api_mobile.php',
        data: FormData.fromMap({
          'action': 'login',
          'username': username,
          'password': password,
        }),
      );
      if (response.data['success'] == true) {
        setToken(response.data['data']['token']);
      }
      return response.data;
    } on DioException catch (e) {
      return {'success': false, 'message': 'Error: ${e.message}'};
    }
  }
  
  // Fungsi untuk mengambil kendaraan
  Future<Map<String, dynamic>> getVehicles() async {
    if (_token == null) return {'success': false, 'message': 'Anda belum login.'};
    try {
      final response = await _dio.post(
        '$_baseUrl/api_mobile.php',
        data: FormData.fromMap({'action': 'get_vehicles'}),
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );
      return response.data;
    } on DioException catch (e) {
      return {'success': false, 'message': 'Error: ${e.message}'};
    }
  }
  
  // Fungsi untuk sinkronisasi perjalanan
  Future<Map<String, dynamic>> syncTrip(Map<String, dynamic> tripData, File photo) async {
    if (_token == null) return {'success': false, 'message': 'Anda belum login.'};
    
    String photoFieldName = tripData['serverId'] == null ? 'start_photo' : 'end_photo';

    FormData formData = FormData.fromMap({
      'action': 'sync_trip',
      'trip_json': tripData,
      photoFieldName: await MultipartFile.fromFile(photo.path),
    });

    try {
        final response = await _dio.post(
        '$_baseUrl/api_mobile.php',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );
      return response.data;
    } on DioException catch (e) {
      return {'success': false, 'message': 'Error: ${e.message}'};
    }
  }
}