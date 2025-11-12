import 'package:flutter/material.dart';
import 'package:hiking_log/screens/hike_detail.screen.dart';
import '../models/hike.dart';
import '../services/database_service.dart';
import '../widgets/hike_card.dart';
import '../widgets/confirmation_dialog.dart';

class HikeListScreen extends StatefulWidget {
  const HikeListScreen({super.key});

  @override
  State<HikeListScreen> createState() => _HikeListScreenState();
}

class _HikeListScreenState extends State<HikeListScreen> {
  late Future<List<Hike>> _hikesFuture;

  @override
  void initState() {
    super.initState();
    _refreshHikes();
  }

  void _refreshHikes() {
    setState(() {
      _hikesFuture = DatabaseService.instance.readAllHikes();
    });
  }

  void _deleteHike(int id) async {
    showDialog(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: 'Delete Hike',
        content: 'Are you sure you want to delete this hike?',
        onConfirm: () async {
          try {
            await DatabaseService.instance.delete(id);
            _refreshHikes();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Hike deleted successfully')),
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error deleting hike: $e')),
            );
          }
        },
      ),
    );
  }

  void _deleteAllHikes() {
    showDialog(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: 'Delete All Hikes',
        content: 'Are you sure you want to delete all hikes? This action cannot be undone.',
        onConfirm: () async {
          try {
            await DatabaseService.instance.deleteAll();
            _refreshHikes();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('All hikes deleted successfully')),
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error deleting hikes: $e')),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Hike>>(
        future: _hikesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No hikes yet. Add your first hike!',
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          final hikes = snapshot.data!;
          return RefreshIndicator(
            onRefresh: () async {
              _refreshHikes();
            },
            child: ListView.builder(
              itemCount: hikes.length,
              itemBuilder: (context, index) {
                final hike = hikes[index];
                return HikeCard(
                  hike: hike,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => HikeDetailScreen(
                          hike: hike,
                          onHikeUpdated: _refreshHikes,
                        ),
                      ),
                    );
                  },
                  onDelete: () => _deleteHike(hike.id!),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "delete_all",
            onPressed: _deleteAllHikes,
            backgroundColor: Colors.red,
            child: const Icon(Icons.delete_forever),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}