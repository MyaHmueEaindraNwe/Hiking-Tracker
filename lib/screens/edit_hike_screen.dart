import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/hike.dart';
import '../services/database_service.dart';
import '../services/location_service.dart';
import '../services/camera_service.dart';
import '../widgets/custom_form_field.dart';

class EditHikeScreen extends StatefulWidget {
  final Hike hike;

  const EditHikeScreen({super.key, required this.hike});

  @override
  State<EditHikeScreen> createState() => _EditHikeScreenState();
}

class _EditHikeScreenState extends State<EditHikeScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _lengthController;
  late final TextEditingController _descriptionController;

  late DateTime _selectedDate;
  late bool _parkingAvailable;
  late String _difficulty;
  String? _imagePath;

  WeatherCondition _weatherCondition = WeatherCondition.sunny;
  final List<String> _difficultyOptions = ['Easy', 'Moderate', 'Hard'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.hike.name);
    _locationController = TextEditingController(text: widget.hike.location);
    _lengthController = TextEditingController(text: widget.hike.length.toString());
    _descriptionController = TextEditingController(text: widget.hike.description ?? '');
    _selectedDate = widget.hike.date;
    _parkingAvailable = widget.hike.parkingAvailable;
    _difficulty = widget.hike.difficulty;
    _imagePath = widget.hike.imagePath;

    _weatherCondition = widget.hike.weatherCondition ?? WeatherCondition.sunny;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _lengthController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime(2020), lastDate: DateTime(2101));
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    final hasPermission = await LocationService.requestLocationPermission();
    if (!hasPermission) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location permission denied')));
      return;
    }

    final position = await LocationService.getCurrentLocation();
    if (position != null) {
      final address = await LocationService.getAddressFromCoordinates(position);
      if (address != null) {
        _locationController.text = address; // 👈 show readable address, not lat/lng
      } else {
        _locationController.text = '${position.latitude}, ${position.longitude}';
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to get current location')));
    }
  }

  Future<void> _takePicture() async {
    final imagePath = await CameraService.takePicture();
    if (imagePath != null) {
      setState(() {
        _imagePath = imagePath;
      });
    }
  }

  Future<void> _pickImageFromGallery() async {
    final imagePath = await CameraService.pickImageFromGallery();
    if (imagePath != null) {
      setState(() {
        _imagePath = imagePath;
      });
    }
  }

  void _updateHike() async {
    if (_formKey.currentState!.validate()) {
      final updatedHike = Hike(
        id: widget.hike.id,
        name: _nameController.text,
        location: _locationController.text,
        date: _selectedDate,
        parkingAvailable: _parkingAvailable,
        length: double.parse(_lengthController.text),
        difficulty: _difficulty,
        description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
        imagePath: _imagePath,
        weatherCondition: _weatherCondition,
      );

      try {
        await DatabaseService.instance.update(updatedHike);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hike updated successfully!')));
        Navigator.of(context).pop(true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error updating hike: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Hike'), backgroundColor: Colors.brown, foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomFormField(label: 'Name of hike', controller: _nameController, validator: (value) => value == null || value.isEmpty ? 'Please enter a name for the hike' : null),
              CustomFormField(
                label: 'Location',
                controller: _locationController,
                validator: (value) => value == null || value.isEmpty ? 'Please enter a location' : null,
                suffixIcon: IconButton(icon: const Icon(Icons.location_on), onPressed: _getCurrentLocation),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: InkWell(
                  onTap: () => _selectDate(context),
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Date of the hike', border: OutlineInputBorder()),
                    child: Text(DateFormat.yMd().format(_selectedDate)),
                  ),
                ),
              ),
              DropdownButtonFormField<bool>(
                decoration: const InputDecoration(labelText: 'Parking available', border: OutlineInputBorder()),
                value: _parkingAvailable,
                items: const [
                  DropdownMenuItem(value: true, child: Text('Yes')),
                  DropdownMenuItem(value: false, child: Text('No')),
                ],
                onChanged: (value) => setState(() => _parkingAvailable = value!),
              ),
              CustomFormField(
                label: 'Length of the hike (km)',
                controller: _lengthController,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the length of the hike';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Level of difficulty', border: OutlineInputBorder()),
                value: _difficulty,
                items: _difficultyOptions.map((String option) => DropdownMenuItem(value: option, child: Text(option))).toList(),
                onChanged: (value) => setState(() => _difficulty = value!),
              ),
              CustomFormField(label: 'Description (optional)', controller: _descriptionController, maxLines: 3),
              const SizedBox(height: 16),
              const Text('Weather Condition', style: TextStyle(fontWeight: FontWeight.bold)),
              Column(
                children: WeatherCondition.values.map((condition) {
                  return RadioListTile<WeatherCondition>(
                    title: Text(condition.name),
                    value: condition,
                    groupValue: _weatherCondition,
                    onChanged: (value) {
                      setState(() {
                        _weatherCondition = value!;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text('Add a photo (optional)', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(onPressed: _takePicture, icon: const Icon(Icons.camera_alt), label: const Text('Take Photo')),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(onPressed: _pickImageFromGallery, icon: const Icon(Icons.photo_library), label: const Text('Gallery')),
                  ),
                ],
              ),
              if (_imagePath != null)
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.file(File(_imagePath!), fit: BoxFit.cover),
                ),
              ElevatedButton(
                onPressed: _updateHike,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.brown, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
                child: const Text('Update Hike'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
