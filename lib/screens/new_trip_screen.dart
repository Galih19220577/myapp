import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';

import '../api/api_service.dart';
import '../database/database_helper.dart';
import '../utils/auth_manager.dart';

class NewTripScreen extends StatefulWidget {
  final ApiService apiService;
  const NewTripScreen({super.key, required this.apiService});

  @override
  State<NewTripScreen> createState() => _NewTripScreenState();
}

class _NewTripScreenState extends State<NewTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final _startKmController = TextEditingController();
  int? _selectedVehicleId;
  File? _startPhoto;

  final ImagePicker _picker = ImagePicker();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  bool _isSaving = false;
  bool _isLoadingVehicles = true;
  List<Map<String, dynamic>> _availableVehicles = [];

  @override
  void initState() {
    super.initState();
    _fetchVehicles();
  }

  Future<void> _fetchVehicles() async {
    try {
      final result = await widget.apiService.getVehicles();
      if (result['success'] == true && mounted) {
        setState(() { _availableVehicles = List<Map<String, dynamic>>.from(result['data']); });
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat kendaraan: ${result['message']}')));
      }
    } catch (e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error jaringan: $e')));
    } finally {
      if(mounted) setState(() { _isLoadingVehicles = false; });
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera, imageQuality: 50);
    if (image != null) setState(() { _startPhoto = File(image.path); });
  }

  Future<void> _saveTrip() async {
    if (_formKey.currentState!.validate() && _startPhoto != null && _selectedVehicleId != null) {
      setState(() { _isSaving = true; });
      User? currentUser = await AuthManager.getUser();
      if (currentUser == null) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: User tidak ditemukan.')));
         setState(() { _isSaving = false; });
         return;
      }
      
      final tripData = {
        'localId': const Uuid().v4(), 'serverId': null, 'userId': currentUser.id,
        'vehicleId': _selectedVehicleId, 'startTime': DateTime.now().toIso8601String(),
        'startKm': int.parse(_startKmController.text), 'startPhotoPath': _startPhoto!.path,
        'endTime': null, 'endKm': null, 'endPhotoPath': null, 'description': null,
        'syncStatus': 'pending',
      };
      await _dbHelper.insertTrip(tripData);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perjalanan berhasil disimpan lokal!')));
        Navigator.of(context).pop();
      }
    } else {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Harap lengkapi semua data dan foto.')));
    }
     if(mounted) setState(() { _isSaving = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mulai Perjalanan Baru')),
      body: _isLoadingVehicles
        ? const Center(child: CircularProgressIndicator())
        : Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              DropdownButtonFormField<int>(
                initialValue: _selectedVehicleId, hint: const Text('Pilih Kendaraan'),
                items: _availableVehicles.map((v) => DropdownMenuItem<int>(value: v['id'], child: Text("${v['brand']} - ${v['license_plate']}"))).toList(),
                onChanged: (value) => setState(() => _selectedVehicleId = value),
                validator: (v) => v == null ? 'Pilih kendaraan' : null,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextFormField(controller: _startKmController, decoration: const InputDecoration(labelText: 'Kilometer Awal', border: OutlineInputBorder()), keyboardType: TextInputType.number, validator: (v) => (v == null || v.isEmpty) ? 'Masukkan kilometer awal' : null),
              const SizedBox(height: 16),
              const Text('Foto Speedometer Awal', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickImage,
                child: Container(
                  height: 200, decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                  child: _startPhoto == null ? const Center(child: Icon(Icons.camera_alt, size: 50, color: Colors.grey)) : Image.file(_startPhoto!, fit: BoxFit.cover, width: double.infinity),
                ),
              ),
               const SizedBox(height: 32),
              _isSaving ? const Center(child: CircularProgressIndicator()) : ElevatedButton(onPressed: _saveTrip, style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)), child: const Text('SIMPAN & MULAI PERJALANAN')),
            ],
          ),
        ),
    );
  }
}
