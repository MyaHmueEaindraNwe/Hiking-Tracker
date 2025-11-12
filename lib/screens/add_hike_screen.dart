import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hiking_log/services/camera_service.dart';
import 'package:hiking_log/services/database_service.dart';
import 'package:hiking_log/services/location_service.dart';
import 'package:hiking_log/widgets/custom_form_field.dart';
import 'package:intl/intl.dart';
import '../models/hike.dart';

class AddHikeScreen extends StatefulWidget {
  const AddHikeScreen({super.key});

  @override
  State<AddHikeScreen> createState() => _AddHikeScreenState();
}

class _AddHikeScreenState extends State<AddHikeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _lengthController = TextEditingController();
  final _descriptionController = TextEditingController();
  WeatherCondition _weatherCondition = WeatherCondition.sunny;

  DateTime _selectedDate = DateTime.now();
  bool _parkingAvailable = true;
  String _difficulty = 'Easy';
  String? _imagePath;
  bool _isConfirming = false;
  bool _hasAttemptedSubmission = false;

  final List<String> _difficultyOptions = ['Easy', 'Moderate', 'Hard'];

  @override
  void initState() {
    super.initState();
    _hasAttemptedSubmission = false;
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
    final position = await LocationService.getCurrentLocation();
    if (position != null) {
      final address = await LocationService.getAddressFromCoordinates(position);
      if (address != null) {
        setState(() {
          _locationController.text = address;
        });
      }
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

  void _submitForm() async {
    if (!_isConfirming) {
      setState(() {
        _hasAttemptedSubmission = true;
      });
      if (_formKey.currentState!.validate()) {
        setState(() {
          _isConfirming = true;
        });
      }
      return;
    }

    try {
      final hike = Hike(
        name: _nameController.text,
        location: _locationController.text,
        date: _selectedDate,
        parkingAvailable: _parkingAvailable,
        length: double.tryParse(_lengthController.text) ?? 0.0,
        difficulty: _difficulty,
        description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
        imagePath: _imagePath,
        weatherCondition: _weatherCondition,
      );

      await DatabaseService.instance.create(hike);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hike added successfully!')));
      }

      _resetForm();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error adding hike: $e')));
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    _locationController.clear();
    _lengthController.clear();
    _descriptionController.clear();
    setState(() {
      _selectedDate = DateTime.now();
      _parkingAvailable = true;
      _difficulty = 'Easy';
      _imagePath = null;
      _isConfirming = false;
    });
  }

  void _editForm() {
    setState(() {
      _isConfirming = false;
      _hasAttemptedSubmission = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isConfirming) {
      return _buildConfirmationScreen();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        autovalidateMode: AutovalidateMode.disabled,
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomFormField(
              label: 'Name of hike',
              controller: _nameController,
              validator: (value) => value == null || value.isEmpty ? 'Please enter a name' : null,
              onChanged: (_) {
                if (_hasAttemptedSubmission) {
                  _formKey.currentState!.validate(); // 🔥 instantly clears red border
                }
              },
            ),
            CustomFormField(
              label: 'Location',
              controller: _locationController,
              validator: (value) => value == null || value.isEmpty ? 'Please enter a location' : null,
              suffixIcon: IconButton(icon: const Icon(Icons.location_on), onPressed: _getCurrentLocation),
              onChanged: (_) {
                if (_hasAttemptedSubmission) {
                  _formKey.currentState!.validate(); // 👈 re-validate instantly
                }
              },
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
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: DropdownButtonFormField<bool>(
                decoration: const InputDecoration(labelText: 'Parking available', border: OutlineInputBorder()),
                value: _parkingAvailable,
                items: const [
                  DropdownMenuItem(value: true, child: Text('Yes')),
                  DropdownMenuItem(value: false, child: Text('No')),
                ],
                onChanged: (value) {
                  setState(() {
                    _parkingAvailable = value!;
                  });
                },
              ),
            ),
            CustomFormField(
              label: 'Length of the hike (km)',
              controller: _lengthController,
              keyboardType: TextInputType.number,
              validator: (value) => value == null || value.isEmpty ? 'Please enter a length' : null,
              onChanged: (_) {
                if (_hasAttemptedSubmission) {
                  _formKey.currentState!.validate(); // 🔥 instantly clears red border
                }
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Level of difficulty', border: OutlineInputBorder()),
                value: _difficulty,
                items: _difficultyOptions.map((String option) {
                  return DropdownMenuItem<String>(value: option, child: Text(option));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _difficulty = value!;
                  });
                },
              ),
            ),
            CustomFormField(label: 'Description (optional)', controller: _descriptionController, maxLines: 3),
            const Text('Weather Condition', style: TextStyle(fontWeight: FontWeight.bold)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: WeatherCondition.values.map((condition) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio<WeatherCondition>(
                      value: condition,
                      groupValue: _weatherCondition,
                      onChanged: (value) {
                        setState(() {
                          _weatherCondition = value!;
                        });
                      },
                    ),
                    Text(condition.name[0].toUpperCase() + condition.name.substring(1)),
                  ],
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
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _submitForm,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.brown, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
              child: const Text('Next'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmationScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Confirm Hike Details', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildDetailRow('Name', _nameController.text),
          _buildDetailRow('Location', _locationController.text),
          _buildDetailRow('Date', DateFormat.yMd().format(_selectedDate)),
          _buildDetailRow('Parking', _parkingAvailable ? 'Available' : 'Not Available'),
          _buildDetailRow('Length', '${_lengthController.text} km'),
          _buildDetailRow('Difficulty', _difficulty),
          if (_descriptionController.text.isNotEmpty) _buildDetailRow('Description', _descriptionController.text),
          _buildDetailRow('Weather', _weatherCondition.name),
          if (_imagePath != null) ...[
            const SizedBox(height: 16),
            const Text('Photo', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Image.file(File(_imagePath!), fit: BoxFit.cover),
            ),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _editForm,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.brown, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: const Text('Confirm'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
