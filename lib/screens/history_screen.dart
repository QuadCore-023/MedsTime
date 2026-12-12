import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/dose_log.dart';
import '../services/meds_storage.dart';

class HistoryScreen extends StatelessWidget {
  final MedsStorage storage;
  final VoidCallback? onOpenDrawer;

  const HistoryScreen({
    super.key,
    required this.storage,
    this.onOpenDrawer,
  });

  @override
  Widget build(BuildContext context) {
    final logs = storage.logs;
    final totalTaken = logs.where((l) => l.action == DoseAction.taken).length;
    final totalSnoozed = logs.where((l) => l.action == DoseAction.snoozed).length;
    final totalSkipped = logs.where((l) => l.action == DoseAction.skipped).length;

    return Scaffold(
      backgroundColor: const Color(0xFF0F151C),
      appBar: AppBar(
        leading: onOpenDrawer != null
            ? IconButton(
                icon: const Icon(Icons.menu),
                onPressed: onOpenDrawer,
              )
            : null,
        title: const Text('Daily Log', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF141D26),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Adherence Stats Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF16212D),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Taken', '$totalTaken', Colors.tealAccent, Icons.check_circle),
                _buildStatItem('Snoozed', '$totalSnoozed', Colors.amberAccent, Icons.snooze),
                _buildStatItem('Skipped', '$totalSkipped', Colors.redAccent, Icons.cancel),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'LOGGED ACTIVITY TIMELINE',
                style: TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2),
              ),
            ),
          ),

          // Timeline Log List
          Expanded(
            child: logs.isEmpty
                ? const Center(
                    child: Text('No medication history logged yet.', style: TextStyle(color: Colors.white54)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: logs.length,
                    itemBuilder: (context, index) {
                      final log = logs[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16212D),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: ListTile(
                          leading: _buildActionIcon(log.action),
                          title: Row(
                            children: [
                              Text(
                                log.medicineName,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                log.dosage,
                                style: const TextStyle(color: Colors.white54, fontSize: 12),
                              ),
                            ],
                          ),
                          subtitle: Text(
                            DateFormat('MMM d, yyyy • hh:mm a').format(log.timestamp),
                            style: const TextStyle(color: Colors.white38, fontSize: 11),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _actionColor(log.action).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              log.action.name.toUpperCase(),
                              style: TextStyle(
                                color: _actionColor(log.action),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ],
    );
  }

  Widget _buildActionIcon(DoseAction action) {
    switch (action) {
      case DoseAction.taken:
        return const CircleAvatar(
          backgroundColor: Color(0xFF00382E),
          child: Icon(Icons.check, color: Colors.tealAccent, size: 20),
        );
      case DoseAction.snoozed:
        return const CircleAvatar(
          backgroundColor: Color(0xFF382A00),
          child: Icon(Icons.snooze, color: Colors.amberAccent, size: 20),
        );
      case DoseAction.skipped:
        return const CircleAvatar(
          backgroundColor: Color(0xFF380000),
          child: Icon(Icons.close, color: Colors.redAccent, size: 20),
        );
    }
  }

  Color _actionColor(DoseAction action) {
    switch (action) {
      case DoseAction.taken:
        return Colors.tealAccent;
      case DoseAction.snoozed:
        return Colors.amberAccent;
      case DoseAction.skipped:
        return Colors.redAccent;
    }
  }
}
