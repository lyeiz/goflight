import 'package:flutter/material.dart';
import '../database/airport_database.dart';
import '../models/models.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/custom_date_picker_dialog.dart';
import 'flight_list_page.dart';
import 'location_picker_page.dart';

/// Search Flight Page persis sesuai DESAIN APPS/Tampilan Icon Flight/2, 5, 7.png
/// & gambar Figma (iPhone 13 mini - 2, 4, 6, 9)
class SearchPage extends StatefulWidget {
  final String? initialFrom;
  final String? initialTo;

  const SearchPage({super.key, this.initialFrom, this.initialTo});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late String _from;
  late String _to;
  late DateTime _departureDate;
  DateTime? _returnDate;
  bool _isRoundTrip = false;
  int _passengers = 1;
  CabinClass _cabinClass = CabinClass.economy;

  @override
  void initState() {
    super.initState();
    _from = widget.initialFrom ?? 'Jakarta';
    _to = widget.initialTo ?? 'Jepang';
    final now = DateTime.now();
    _departureDate = DateTime(now.year, now.month, now.day).add(
      const Duration(days: 1),
    );
  }

  void _swapLocations() {
    setState(() {
      final temp = _from;
      _from = _to;
      _to = temp;
    });
  }

  Future<void> _pickLocation({required bool isOrigin}) async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => LocationPickerPage(
          initial: isOrigin ? _from : _to,
          title: isOrigin ? 'Departure' : 'Arrived',
        ),
      ),
    );
    if (result != null && result.isNotEmpty) {
      setState(() {
        if (isOrigin) {
          _from = result;
        } else {
          _to = result;
        }
      });
    }
  }

  Future<void> _pickDepartureDate() async {
    final picked = await showGoFlightDatePicker(
      context: context,
      initialDate: _departureDate,
      title: 'Pilih Tanggal Keberangkatan',
    );
    if (picked != null) {
      setState(() {
        _departureDate = picked;
        if (_returnDate != null && _returnDate!.isBefore(_departureDate)) {
          _returnDate = _departureDate.add(const Duration(days: 3));
        }
      });
    }
  }

  Future<void> _pickReturnDate() async {
    final picked = await showGoFlightDatePicker(
      context: context,
      initialDate: _returnDate ?? _departureDate.add(const Duration(days: 3)),
      firstDate: _departureDate,
      title: 'Pilih Tanggal Kepulangan',
    );
    if (picked != null) {
      setState(() => _returnDate = picked);
    }
  }

  Future<void> _pickPassengers() async {
    final result = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _PassengerPickerSheet(initial: _passengers),
    );
    if (result != null) {
      setState(() => _passengers = result);
    }
  }

  Future<void> _pickCabinClass() async {
    final result = await showModalBottomSheet<CabinClass>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _FigmaClassPickerSheet(initial: _cabinClass),
    );
    if (result != null) {
      setState(() => _cabinClass = result);
    }
  }

  void _performSearch() {
    if (_from.toLowerCase() == _to.toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kota asal dan tujuan tidak boleh sama.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final appState = AppStateScope.of(context);
    final results = appState.searchFlights(
      from: _from,
      to: _to,
      date: _departureDate,
      cabinClass: _cabinClass,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FlightListPage(
          flights: results.flights,
          from: _from,
          to: _to,
          departure: _departureDate,
          passengers: _passengers,
          cabinClass: _cabinClass,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final originInfo = findDestination(_from);
    final destInfo = findDestination(_to);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.royalBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Search',
          style: TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Route Selector: Dari + Dotted Vertical Line + Swap Button + Ke
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Vertical dashed line between Dari & Ke icon cards
                      const Positioned(
                        left: 25,
                        top: 54,
                        child: _VerticalDashedLine(height: 54),
                      ),
                      Column(
                        children: [
                          // DARI
                          _SearchSelectorRow(
                            icon: Icons.airplanemode_active_rounded,
                            rotateIcon: true,
                            label: 'Dari',
                            value: _from,
                            subtitle: '${originInfo.code} · Departure',
                            onTap: () => _pickLocation(isOrigin: true),
                            rightDividerPadding: 44,
                          ),
                          const SizedBox(height: 18),
                          // KE
                          _SearchSelectorRow(
                            icon: Icons.airplanemode_active_rounded,
                            rotateIcon: true,
                            label: 'Ke',
                            value: _to,
                            subtitle: '${destInfo.code} · Arrived',
                            onTap: () => _pickLocation(isOrigin: false),
                          ),
                        ],
                      ),
                      // Swap arrows ↑↓ on right side of divider (persis Figma)
                      Positioned(
                        right: 0,
                        top: 52,
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            onTap: _swapLocations,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: AppShadows.soft,
                              ),
                              child: const Icon(
                                Icons.swap_vert_rounded,
                                color: AppColors.textDark,
                                size: 26,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // TANGGAL BERANGKAT (persis Figma)
                  _SearchSelectorRow(
                    icon: Icons.calendar_month_outlined,
                    label: 'Tanggal Berangkat',
                    value: formatIndonesianFullDate(_departureDate),
                    onTap: _pickDepartureDate,
                  ),
                  const SizedBox(height: 16),

                  // Pulang-Pergi Toggle (Traveloka-style)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.sync_alt_rounded,
                            size: 18,
                            color: AppColors.primaryBlue,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Pulang-Pergi',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                      Switch(
                        value: _isRoundTrip,
                        activeTrackColor: AppColors.royalBlue,
                        onChanged: (val) {
                          setState(() {
                            _isRoundTrip = val;
                            if (val && _returnDate == null) {
                              _returnDate =
                                  _departureDate.add(const Duration(days: 3));
                            }
                          });
                        },
                      ),
                    ],
                  ),
                  if (_isRoundTrip) ...[
                    const SizedBox(height: 8),
                    _SearchSelectorRow(
                      icon: Icons.event_available_outlined,
                      label: 'Tanggal Pulang',
                      value: formatIndonesianFullDate(
                        _returnDate ??
                            _departureDate.add(const Duration(days: 3)),
                      ),
                      onTap: _pickReturnDate,
                    ),
                  ],
                  const SizedBox(height: 28),

                  // PENUMPANG & KELAS Side-by-Side (persis Figma)
                  Row(
                    children: [
                      Expanded(
                        child: _CompactSelectorBox(
                          icon: Icons.person_rounded,
                          label: 'Penumpang',
                          value: '$_passengers',
                          onTap: _pickPassengers,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: _CompactSelectorBox(
                          icon: Icons.airline_seat_recline_normal_rounded,
                          label: 'Kelas',
                          value: cabinClassShortLabel(_cabinClass),
                          onTap: _pickCabinClass,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Bottom Royal Blue Search Button (persis Figma)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(36, 10, 36, 22),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _performSearch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ctaBlue,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shadowColor: AppColors.ctaBlue.withValues(alpha: 0.35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Search',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchSelectorRow extends StatelessWidget {
  final IconData icon;
  final bool rotateIcon;
  final String label;
  final String value;
  final String? subtitle;
  final VoidCallback onTap;
  final double rightDividerPadding;

  const _SearchSelectorRow({
    required this.icon,
    this.rotateIcon = false,
    required this.label,
    required this.value,
    this.subtitle,
    required this.onTap,
    this.rightDividerPadding = 0,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Shadowed white square icon box (persis Figma)
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Transform.rotate(
                angle: rotateIcon ? 0.65 : 0,
                child: Icon(icon, size: 30, color: const Color(0xFF111111)),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            value,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 1),
                            Text(
                              subtitle!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.primaryBlue,
                      size: 24,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: EdgeInsets.only(right: rightDividerPadding),
                  child: Container(
                    height: 1.2,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactSelectorBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _CompactSelectorBox({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(icon, size: 26, color: const Color(0xFF111111)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.primaryBlue,
                size: 22,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(height: 1.2, color: Colors.black87),
        ],
      ),
    );
  }
}

class _VerticalDashedLine extends StatelessWidget {
  final double height;

  const _VerticalDashedLine({required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(
          6,
          (_) => Container(
            width: 3,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.royalBlue,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}

/// Passenger Picker Bottom Sheet (matching PDF page 15)
class _PassengerPickerSheet extends StatefulWidget {
  final int initial;

  const _PassengerPickerSheet({required this.initial});

  @override
  State<_PassengerPickerSheet> createState() => _PassengerPickerSheetState();
}

class _PassengerPickerSheetState extends State<_PassengerPickerSheet> {
  late int _count;

  @override
  void initState() {
    super.initState();
    _count = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Jumlah Penumpang',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  iconSize: 42,
                  onPressed: _count > 1 ? () => setState(() => _count--) : null,
                  icon: Icon(
                    Icons.remove_circle_outline_rounded,
                    color: _count > 1
                        ? AppColors.textDark
                        : Colors.grey.shade300,
                  ),
                ),
                Column(
                  children: [
                    Text(
                      '$_count',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const Text(
                      'Penumpang',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  iconSize: 42,
                  onPressed: _count < 9 ? () => setState(() => _count++) : null,
                  icon: Icon(
                    Icons.add_circle_outline_rounded,
                    color: _count < 9
                        ? AppColors.textDark
                        : Colors.grey.shade300,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 190,
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(_count),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.ctaBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Pilih',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Royal Blue Class Picker Bottom Sheet persis sesuai Tampilan Icon Flight/7.png & iPhone 13 mini - 9
class _FigmaClassPickerSheet extends StatelessWidget {
  final CabinClass initial;

  const _FigmaClassPickerSheet({required this.initial});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.royalBlue,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 72,
              height: 2,
              color: Colors.white.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 14),
            const Text(
              'Kelas Penerbangan',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              height: 1,
              width: double.infinity,
              color: Colors.white.withValues(alpha: 0.8),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 22, 32, 26),
              child: Column(
                children: CabinClass.values.map((cabin) {
                  final selected = cabin == initial;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      elevation: 4,
                      shadowColor: Colors.black.withValues(alpha: 0.2),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => Navigator.of(context).pop(cabin),
                        child: Container(
                          width: double.infinity,
                          height: 58,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                cabinClassLabel(cabin),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                              ),
                              if (selected) ...[
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.royalBlue,
                                  size: 20,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
