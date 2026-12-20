import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'booking_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.state});
  final AppState state;
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _category = 'All';

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.state,
        builder: (context, _) {
          final s = widget.state;
          return Scaffold(
            appBar: AppBar(title: const Text('Book a service')),
            body: switch (s.status) {
              LoadStatus.loading => const Center(child: CircularProgressIndicator()),
              LoadStatus.error => Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.cloud_off, size: 48),
                    const SizedBox(height: 8),
                    Text(s.error ?? 'Something went wrong'),
                    const SizedBox(height: 8),
                    FilledButton(onPressed: s.loadServices, child: const Text('Retry')),
                  ]),
                ),
              LoadStatus.ready => _list(s),
            },
          );
        },
      );

  Widget _list(AppState s) {
    final cats = ['All', ...{for (final x in s.services) x.category}];
    final items = s.services.where((x) => _category == 'All' || x.category == _category).toList();
    return Column(children: [
      SizedBox(
        height: 56,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          children: [
            for (final c in cats)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(c),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                ),
              ),
          ],
        ),
      ),
      Expanded(
        child: LayoutBuilder(builder: (context, c) {
          final cols = (c.maxWidth / 360).floor().clamp(1, 4);
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              mainAxisExtent: 130,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) => _ServiceCard(
              service: items[i],
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BookingScreen(state: s, service: items[i])),
              ),
            ),
          );
        }),
      ),
    ]);
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.onTap});
  final Service service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(service.name, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(service.description,
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              const Spacer(),
              Row(children: [
                const Icon(Icons.schedule, size: 16),
                Text(' ${service.durationMinutes} min'),
                const Spacer(),
                Text('\$${service.price.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleSmall),
              ]),
            ]),
          ),
        ),
      );
}
