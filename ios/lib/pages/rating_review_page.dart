import 'package:flutter/material.dart';
import '../models/models.dart';

class RatingReviewPage extends StatefulWidget {
  final Booking booking;
  const RatingReviewPage({super.key, required this.booking});

  @override
  State<RatingReviewPage> createState() => _RatingReviewPageState();
}

class _RatingReviewPageState extends State<RatingReviewPage> {
  double _rating = 5;
  final _reviewController = TextEditingController();

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beri Rating & Review')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: Text(widget.booking.flight.airline),
              subtitle: Text(
                '${widget.booking.flight.fromAirport} → ${widget.booking.flight.toAirport}',
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Berapa rating untuk penerbangan ini?',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (i) => IconButton(
                  iconSize: 40,
                  icon: Icon(
                    i < _rating ? Icons.star : Icons.star_border,
                    color: Colors.orange,
                  ),
                  onPressed: () => setState(() => _rating = (i + 1).toDouble()),
                ),
              ),
            ),
          ),
          Center(
            child: Text(
              '${_rating.toInt()} dari 5 bintang',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Tuliskan review Anda (opsional)',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _reviewController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText:
                  'Bagaimana pengalaman Anda? Apakah pelayanan, makanan, dan kenyamanan baik?',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              widget.booking.rating = _rating;
              widget.booking.reviewText = _reviewController.text.trim();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Terima kasih atas review Anda!'),
                  backgroundColor: Colors.green,
                ),
              );

              Navigator.of(context).pop();
            },
            child: const Text('Kirim Review'),
          ),
        ],
      ),
    );
  }
}
