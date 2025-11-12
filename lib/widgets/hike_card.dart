import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/hike.dart';

class HikeCard extends StatelessWidget {
  final Hike hike;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const HikeCard({
    super.key,
    required this.hike,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: hike.imagePath != null
            ? CircleAvatar(
                backgroundImage: FileImage(File(hike.imagePath!)),
                radius: 30,
              )
            : CircleAvatar(
                backgroundColor: Colors.brown.shade300,
                radius: 30,
                child: const Icon(Icons.hiking, color: Colors.white),
              ),
        title: Text(
          hike.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Location: ${hike.location}'),
            Text('Date: ${DateFormat.yMd().format(hike.date)}'),
            Text('Length: ${hike.length} km'),
            Text('Difficulty: ${hike.difficulty}'),
            Text('Parking: ${hike.parkingAvailable ? 'Available' : 'Not Available'}'),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: onDelete,
        ),
        onTap: onTap,
      ),
    );
  }
}