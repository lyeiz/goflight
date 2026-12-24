import 'package:flutter/material.dart';
import '../utils/helpers.dart';

/// Menampilkan logo maskapai (PNG dari assets atau badge elegan untuk maskapai lain)
class AirlineLogo extends StatelessWidget {
  final String airline;
  final double width;
  final double height;

  const AirlineLogo({
    super.key,
    required this.airline,
    this.width = 92,
    this.height = 42,
  });

  @override
  Widget build(BuildContext context) {
    final asset = airlineLogoAsset(airline);
    if (asset != null) {
      return Image.asset(
        asset,
        width: width,
        height: height,
        cacheWidth: (width * 2).round(),
        filterQuality: FilterQuality.medium,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _buildFallbackBadge(),
      );
    }
    return _buildFallbackBadge();
  }

  Widget _buildFallbackBadge() {
    final lower = airline.toLowerCase();
    Color bg = const Color(0xFF0A58FF);
    String shortText = airline.isNotEmpty
        ? airline.substring(0, airline.length >= 2 ? 2 : 1).toUpperCase()
        : 'GF';

    if (lower.contains('citilink')) {
      bg = const Color(0xFF00A651);
      shortText = 'Citilink';
    } else if (lower.contains('singapore')) {
      bg = const Color(0xFFF39C12);
      shortText = 'SQ Air';
    } else if (lower.contains('airasia')) {
      bg = const Color(0xFFE51919);
      shortText = 'AirAsia';
    }

    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: bg.withValues(alpha: 0.3)),
      ),
      alignment: Alignment.center,
      child: Text(
        shortText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: bg,
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
      ),
    );
  }
}

/// VISA card badge sesuai desain Figma Pembayaran
class VisaBadge extends StatelessWidget {
  const VisaBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(height: 8, color: const Color(0xFF1A1F71)),
          const Expanded(
            child: Center(
              child: Text(
                'VISA',
                style: TextStyle(
                  color: Color(0xFF1A1F71),
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  fontSize: 16,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
          Container(height: 8, color: const Color(0xFFF7B600)),
        ],
      ),
    );
  }
}

/// Mastercard overlapping circles badge sesuai desain Figma Pembayaran
class MastercardBadge extends StatelessWidget {
  const MastercardBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 68,
      height: 44,
      child: Center(
        child: SizedBox(
          width: 58,
          height: 36,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEB001B),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF79E1B).withValues(alpha: 0.9),
                    shape: BoxShape.circle,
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
