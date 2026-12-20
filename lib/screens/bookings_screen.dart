import 'package:flutter/material.dart';
import '../state/app_state.dart';
import 'format.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final list = [...state.bookings]..sort((a, b) => a.start.compareTo(b.start));
          return Scaffold(
            appBar: AppBar(title: const Text('My bookings')),
            body: list.isEmpty
                ? const Center(child: Text('No bookings yet. Pick a service to get started.'))
                : ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final b = list[i];
                      return ListTile(
                        leading: Icon(b.cancelled ? Icons.event_busy : Icons.event_available),
                        title: Text(b.serviceName,
                            style: b.cancelled
                                ? const TextStyle(decoration: TextDecoration.lineThrough)
                                : null),
                        subtitle: Text(fmtDateTime(b.start)),
                        trailing: b.cancelled
                            ? const Text('Cancelled')
                            : IconButton(
                                tooltip: 'Cancel booking',
                                icon: const Icon(Icons.cancel_outlined),
                                onPressed: () async {
                                  final ok = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text('Cancel booking?'),
                                      content: Text(b.serviceName),
                                      actions: [
                                        TextButton(
                                            onPressed: () => Navigator.pop(context, false),
                                            child: const Text('Keep')),
                                        TextButton(
                                            onPressed: () => Navigator.pop(context, true),
                                            child: const Text('Cancel booking')),
                                      ],
                                    ),
                                  );
                                  if (ok == true) await state.cancel(b.id);
                                },
                              ),
                      );
                    },
                  ),
          );
        },
      );
}
