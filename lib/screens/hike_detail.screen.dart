import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/hike.dart';
import 'edit_hike_screen.dart';

class HikeDetailScreen extends StatelessWidget {
  final Hike hike;
  final VoidCallback onHikeUpdated;

  const HikeDetailScreen({
    super.key,
    required this.hike,
    required this.onHikeUpdated,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(hike.name),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => EditHikeScreen(hike: hike),
                ),
              );
              if (result == true) {
                onHikeUpdated();
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hike.imagePath != null)
              Container(
                width: double.infinity,
                height: 250,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(hike.imagePath!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            _buildDetailCard('Location', hike.location),
            _buildDetailCard('Date', DateFormat.yMd().format(hike.date)),
            _buildDetailCard('Parking', hike.parkingAvailable ? 'Available' : 'Not Available'),
            _buildDetailCard('Length', '${hike.length} km'),
            _buildDetailCard('Difficulty', hike.difficulty),
            if (hike.description != null && hike.description!.isNotEmpty)
              _buildDetailCard('Description', hike.description!),
            if (hike.weatherCondition != null && hike.weatherCondition!.isNotEmpty)
              _buildDetailCard('Weather Condition', hike.weatherCondition!),
            if (hike.recommendedGear != null && hike.recommendedGear!.isNotEmpty)
              _buildDetailCard('Recommended Gear', hike.recommendedGear!),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(String title, String content) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              content,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}