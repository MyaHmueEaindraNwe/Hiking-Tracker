import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/hike.dart';
import 'edit_hike_screen.dart';

class HikeDetailScreen extends StatelessWidget {
  final Hike hike;
  final VoidCallback onHikeUpdated;

  const HikeDetailScreen({super.key, required this.hike, required this.onHikeUpdated});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hike Details'), backgroundColor: Colors.brown, foregroundColor: Colors.white),
      backgroundColor: Colors.grey.shade100,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (hike.imagePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(hike.imagePath!), width: double.infinity, height: 220, fit: BoxFit.cover),
              ),
            const SizedBox(height: 16),

            // Mountain Name
            Text(
              hike.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.brown),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Details card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildDetailRow('Location', hike.location),
                    _divider(),
                    _buildDetailRow('Date', DateFormat.yMMMd().format(hike.date)),
                    _divider(),
                    _buildDetailRow('Parking', hike.parkingAvailable ? 'Available' : 'Not Available'),
                    _divider(),
                    _buildDetailRow('Length', '${hike.length} km'),
                    _divider(),
                    _buildDetailRow('Difficulty', hike.difficulty),

                    if (hike.weatherCondition != null) ...[_divider(), _buildDetailRow('Weather', hike.weatherCondition!.name[0].toUpperCase() + hike.weatherCondition!.name.substring(1))],

                    if (hike.description != null && hike.description!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          'Description',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.brown),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerStart, // 👈 ensures left alignment
                        child: Text(
                          hike.description!,
                          textAlign: TextAlign.start, // 👈 optional but reinforces left alignment
                          style: const TextStyle(fontSize: 16, height: 1.4),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // Edit button inside the card
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.brown,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.edit, color: Colors.white),
                        label: const Text(
                          'Edit Hike',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        onPressed: () async {
                          final result = await Navigator.of(context).push(MaterialPageRoute(builder: (context) => EditHikeScreen(hike: hike)));
                          if (result == true) {
                            onHikeUpdated();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Divider(color: Colors.grey.shade300, thickness: 1, height: 12);

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.brown),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
