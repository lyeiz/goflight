import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state_scope.dart';
import 'flight_list_page.dart';
import 'location_picker_page.dart';
import 'flight_schedule_search_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String _from = 'Jakarta';
  String _to = 'Tokyo';
  late DateTime _date;
  int _passengers = 1;
  CabinClass _cabinClass = CabinClass.economy;

  @override
  void initState() {
    super.initState();
    _date = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _LocationSelector(
            label: 'Dari',
            value: _from,
            onTap: () async {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      LocationPickerPage(initial: _from, title: 'Departure'),
                ),
              );
              if (result is String) {
                setState(() => _from = result);
              }
            },
          ),
          const SizedBox(height: 8),
          _LocationSelector(
            label: 'Ke',
            value: _to,
            onTap: () async {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      LocationPickerPage(initial: _to, title: 'Arrived'),
                ),
              );
              if (result is String) {
                setState(() => _to = result);
              }
            },
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tanggal Berangkat'),
            subtitle: Text(formatDate(_date)),
            trailing: const Icon(Icons.calendar_month),
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: now,
                lastDate: DateTime(now.year + 2),
              );
              if (picked != null) {
                setState(() => _date = picked);
              }
            },
          ),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Penumpang'),
                  subtitle: Text('$_passengers'),
                  trailing: const Icon(Icons.keyboard_arrow_down),
                  onTap: () async {
                    final result = await showModalBottomSheet<int>(
                      context: context,
                      builder: (_) => _NumberPickerSheet(
                        initial: _passengers,
                        title: 'Jumlah Penumpang',
                      ),
                    );
                    if (result != null) {
                      setState(() => _passengers = result);
                    }
                  },
                ),
              ),
              Expanded(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Kelas'),
                  subtitle: Text(cabinClassLabel(_cabinClass)),
                  trailing: const Icon(Icons.keyboard_arrow_down),
                  onTap: () async {
                    final result = await showModalBottomSheet<CabinClass>(
                      context: context,
                      builder: (_) => _ClassPickerSheet(initial: _cabinClass),
                    );
                    if (result != null) {
                      setState(() => _cabinClass = result);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final appState = AppStateScope.of(context);
                final results = appState.searchFlights(
                  from: _from,
                  to: _to,
                  date: _date,
                );
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FlightListPage(
                      flights: results.flights,
                      from: _from,
                      to: _to,
                      departure: _date,
                    ),
                  ),
                );
              },
              child: const Text('Search'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const FlightScheduleSearchPage(),
                  ),
                );
              },
              child: const Text('Cari Jadwal Penerbangan'),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationSelector extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  const _LocationSelector({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.flight_takeoff),
      title: Text(label),
      subtitle: Text(value),
      trailing: const Icon(Icons.keyboard_arrow_down),
      onTap: onTap,
    );
  }
}

class _NumberPickerSheet extends StatefulWidget {
  final int initial;
  final String title;
  const _NumberPickerSheet({
    required this.initial,
    required this.title,
  });
  @override
  State<_NumberPickerSheet> createState() => _NumberPickerSheetState();
}

class _NumberPickerSheetState extends State<_NumberPickerSheet> {
  late int _value;
  @override
  void initState() {
    super.initState();
    _value = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                  onPressed: () {
                    if (_value > 1) {
                      setState(() => _value--);
                    }
                  },
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_value', style: const TextStyle(fontSize: 24)),
                IconButton(
                  onPressed: () {
                    setState(() => _value++);
                  },
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(_value),
              child: const Text('Pilih'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassPickerSheet extends StatelessWidget {
  final CabinClass initial;
  const _ClassPickerSheet({required this.initial});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Kelas Penerbangan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            for (var c in CabinClass.values)
              ListTile(
                title: Text(cabinClassLabel(c)),
                trailing: c == initial ? const Icon(Icons.check_circle) : null,
                onTap: () => Navigator.of(context).pop(c),
              ),
          ],
        ),
      ),
    );
  }
}

// =====================
// Helper Functions
// =====================

String _two(int n) => n.toString().padLeft(2, '0');

String formatDate(DateTime d) => '${_two(d.day)}-${_two(d.month)}-${d.year}';

String formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

String cabinClassLabel(CabinClass c) {
  switch (c) {
    case CabinClass.economy:
      return 'Ekonomi';
    case CabinClass.firstClass:
      return 'First Class';
    case CabinClass.business:
      return 'Business';
  }
}
