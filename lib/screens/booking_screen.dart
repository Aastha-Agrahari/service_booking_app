import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'format.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.state, required this.service});
  final AppState state;
  final Service service;
  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late DateTime _day;
  DateTime? _slot;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _day = DateTime(n.year, n.month, n.day);
  }

  Future<void> _pickDay() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (d != null) setState(() { _day = d; _slot = null; });
  }

  Future<void> _confirm() async {
    setState(() => _busy = true);
    try {
      final b = await widget.state.book(widget.service, _slot!);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
          title: const Text('Booking confirmed'),
          content: Text('${b.serviceName}\n${fmtDateTime(b.start)}\nRef: ${b.id}'),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
        ),
      );
      if (mounted) Navigator.pop(context);
    } on BookingException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      setState(() => _slot = null);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state, svc = widget.service;
    return Scaffold(
      appBar: AppBar(title: Text(svc.name)),
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) {
          final slots = s.slotsFor(svc, _day);
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                Text(svc.description),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _pickDay,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(fmtDate(_day)),
                ),
                const SizedBox(height: 16),
                Text('Available times', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final t in slots)
                    ChoiceChip(
                      label: Text(fmtTime(t)),
                      selected: _slot == t,
                      onSelected: s.isSlotAvailable(svc, t)
                          ? (_) => setState(() => _slot = t)
                          : null, // disabled = taken or past
                    ),
                ]),
                if (slots.every((t) => !s.isSlotAvailable(svc, t)))
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text('No slots left on this day. Try another date.'),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _slot == null || _busy ? null : _confirm,
                  child: Text(_slot == null
                      ? 'Select a time'
                      : 'Confirm \$${svc.price.toStringAsFixed(2)} · ${fmtTime(_slot!)}'),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}
