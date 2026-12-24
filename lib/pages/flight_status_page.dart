import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/custom_date_picker_dialog.dart';
import 'location_picker_page.dart';

/// Flight Status Page persis sesuai DESAIN APPS/Tampilan Icon Flight Status/2.png
class FlightStatusPage extends StatefulWidget {
  const FlightStatusPage({super.key});

  @override
  State<FlightStatusPage> createState() => _FlightStatusPageState();
}

class _FlightStatusPageState extends State<FlightStatusPage> {
  String _from = 'Jakarta';
  String _to = 'Jepang';
  late DateTime _date;
  List<Flight> _statusList = [];
  bool _isRefreshing = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _date = DateTime(now.year, now.month, now.day);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _loadStatus();
      _initialized = true;
    }
  }

  void _loadStatus() {
    final appState = AppStateScope.of(context);
    setState(() {
      _statusList = appState.searchStatus(
        from: _from,
        to: _to,
        date: _date,
      );
    });
  }

  Future<void> _refreshStatus() async {
    setState(() => _isRefreshing = true);
    await Future.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;
    _loadStatus();
    setState(() => _isRefreshing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Status penerbangan berhasil diperbarui (Real-time).'),
        backgroundColor: AppColors.primaryBlue,
      ),
    );
  }

  Future<void> _pickCity({required bool isFrom}) async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => LocationPickerPage(
          initial: isFrom ? _from : _to,
          title: isFrom ? 'Departure' : 'Arrived',
        ),
      ),
    );
    if (result != null && result.isNotEmpty) {
      setState(() {
        if (isFrom) {
          _from = result;
        } else {
          _to = result;
        }
      });
      _loadStatus();
    }
  }

  Future<void> _pickDate() async {
    final picked = await showGoFlightDatePicker(
      context: context,
      initialDate: _date,
      title: 'Pilih Tanggal Penerbangan',
    );
    if (picked != null) {
      setState(() => _date = picked);
      _loadStatus();
    }
  }

  Color _dotColor(FlightStatusType status) {
    switch (status) {
      case FlightStatusType.onTime:
        return AppColors.statusOnTime;
      case FlightStatusType.delayed:
        return AppColors.statusDelayed;
      case FlightStatusType.cancelled:
        return AppColors.statusCancelled;
      case FlightStatusType.idle:
        return AppColors.primaryBlue;
    }
  }

  void _showFlightDetailSheet(Flight f) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${f.airline} (${f.id})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _dotColor(f.status).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      flightStatusLabel(f.status, delayMinutes: f.delayMinutes)
                          .replaceAll('\n', ' '),
                      style: TextStyle(
                        color: f.status == FlightStatusType.delayed
                            ? Colors.orange.shade800
                            : _dotColor(f.status),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                '${f.from} (${f.fromAirport}) → ${f.to} (${f.toAirport})',
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _MiniInfo(
                    label: 'Jadwal Berangkat',
                    value: formatTimeDot(f.departure),
                  ),
                  _MiniInfo(
                    label: 'Estimasi Tiba',
                    value: formatTimeDot(f.arrival),
                  ),
                  _MiniInfo(
                    label: 'Terminal / Gate',
                    value: '${f.terminal} · ${f.gate}',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Tutup'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final reminderKey = '$_from-$_to-${formatDate(_date)}';
    final hasReminder = appState.flightReminders.contains(reminderKey);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Flight Status',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(26, 26, 26, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // From: Jakarta (persis Figma)
                  _StatusInputBlock(
                    label: 'From:',
                    value: _from,
                    onTap: () => _pickCity(isFrom: true),
                  ),
                  const SizedBox(height: 20),
                  // To: Jepang
                  _StatusInputBlock(
                    label: 'To:',
                    value: _to,
                    onTap: () => _pickCity(isFrom: false),
                  ),
                  const SizedBox(height: 20),
                  // Date: Minggu 20 Juli 2025
                  _StatusInputBlock(
                    label: 'Date:',
                    value: formatIndonesianFullDate(_date),
                    onTap: _pickDate,
                  ),
                  const SizedBox(height: 28),

                  // Centered Royal Blue Search Button (persis Figma)
                  Center(
                    child: SizedBox(
                      width: 245,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _refreshStatus,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.ctaBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _isRefreshing
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Search',
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Status Results List (persis Figma: plane icon, Airline, Green/Yellow/Red dot, status text)
                  for (final f in _statusList) ...[
                    InkWell(
                      onTap: () => _showFlightDetailSheet(f),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Transform.rotate(
                              angle: 0.65,
                              child: const Icon(
                                Icons.airplanemode_active_rounded,
                                size: 30,
                                color: Color(0xFF111111),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    f.airline,
                                    style: const TextStyle(
                                      fontSize: 17.5,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  Text(
                                    '${f.id} · ${formatTimeDot(f.departure)} (${f.gate})',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: _dotColor(f.status),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 78,
                              child: Text(
                                flightStatusLabel(
                                  f.status,
                                  delayMinutes: f.delayMinutes,
                                ),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textDark,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: Colors.black54),
                  ],
                ],
              ),
            ),
          ),

          // Bottom Action Buttons: Refresh Status | Set Flight Reminder (persis Figma)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: Row(
                children: [
                  Expanded(
                    child: _ShadowedWhiteAction(
                      icon: Icons.refresh_rounded,
                      label: 'Refresh Status',
                      onTap: _refreshStatus,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _ShadowedWhiteAction(
                      icon: hasReminder
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_none_rounded,
                      iconColor: hasReminder
                          ? AppColors.primaryBlue
                          : const Color(0xFF111111),
                      label:
                          hasReminder ? 'Reminder Active' : 'Set Flight Reminder',
                      onTap: () {
                        final added =
                            appState.toggleFlightReminder(reminderKey);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              added
                                  ? 'Pengingat penerbangan $_from → $_to aktif!'
                                  : 'Pengingat penerbangan dimatikan.',
                            ),
                            backgroundColor: AppColors.primaryBlue,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusInputBlock extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _StatusInputBlock({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 20),
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.primaryBlue,
            ),
          ],
        ),
      ),
    );
  }
}

class _ShadowedWhiteAction extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final VoidCallback onTap;

  const _ShadowedWhiteAction({
    required this.icon,
    this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: iconColor ?? const Color(0xFF111111)),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  final String label;
  final String value;

  const _MiniInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
        ),
      ],
    );
  }
}
