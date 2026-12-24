import 'package:flutter/material.dart';
import '../database/airport_database.dart';
import '../theme/app_theme.dart';

/// Location Picker persis sesuai DESAIN APPS/Tampilan Icon Flight/3.png & iPhone 13 mini - 3
class LocationPickerPage extends StatefulWidget {
  final String initial;
  final String title;

  const LocationPickerPage({
    super.key,
    required this.initial,
    required this.title,
  });

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<AirportDestination> get _filteredDestinations {
    if (_query.trim().isEmpty) return AIRPORT_DESTINATIONS;
    final q = _query.trim().toLowerCase();
    return AIRPORT_DESTINATIONS.where((d) {
      return d.city.toLowerCase().contains(q) ||
          d.country.toLowerCase().contains(q) ||
          d.code.toLowerCase().contains(q) ||
          d.airportName.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredDestinations;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Royal Blue Header + Rounded White Search Input (persis Figma 3.png)
          Container(
            width: double.infinity,
            color: AppColors.royalBlue,
            padding: EdgeInsets.fromLTRB(
              14,
              MediaQuery.of(context).padding.top + 14,
              14,
              18,
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: AppShadows.soft,
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v),
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.textDark,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.transparent,
                        hintText: 'Where you want to go?',
                        hintStyle: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 15,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.primaryBlue,
                          size: 26,
                        ),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _query = '');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Location List
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Text(
                      'Kota atau bandara tidak ditemukan.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final dest = items[index];
                      final isSelected =
                          dest.city.toLowerCase() ==
                                  widget.initial.toLowerCase() ||
                              dest.country.toLowerCase() ==
                                  widget.initial.toLowerCase();

                      return RepaintBoundary(
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(dest.city),
                          child: Container(
                            color: isSelected
                                ? AppColors.selectedBlue
                                : Colors.white,
                            padding: const EdgeInsets.fromLTRB(22, 14, 22, 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        dest.city,
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected
                                              ? Colors.white
                                              : AppColors.textDark,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? Colors.white
                                                .withValues(alpha: 0.22)
                                            : const Color(0xFFEEF2FF),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        dest.code,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected
                                              ? Colors.white
                                              : AppColors.primaryBlue,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${widget.title} · ${dest.airportName}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: isSelected
                                        ? Colors.white.withValues(alpha: 0.9)
                                        : AppColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  height: 1,
                                  width:
                                      MediaQuery.of(context).size.width * 0.65,
                                  color: isSelected
                                      ? Colors.white.withValues(alpha: 0.7)
                                      : Colors.grey.shade400,
                                ),
                              ],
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
}
