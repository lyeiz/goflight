/// Enums untuk Go Flight Application

/// Tipe kelas penerbangan (sesuai UI/UX: Ekonomi, Ekonomi Premium, Bisnis)
enum CabinClass {
  economy, // Ekonomi / Reguler
  firstClass, // Ekonomi Premium
  business, // Bisnis
}

/// Metode pembayaran yang tersedia
enum PaymentMethod {
  visa, // Kartu Kredit Visa
  masterCard, // Kartu Kredit Mastercard
  atm, // Transfer Bank / Virtual Account
  qris, // QRIS
  eWallet, // Dompet Digital (GoPay, OVO, DANA)
  payLater, // TPayLater
}

/// Status penerbangan
enum FlightStatusType {
  idle, // Dijadwalkan / Siap Berangkat
  onTime, // On Time
  delayed, // Delayed 15 Min
  cancelled, // Cancelled
}

/// Status pemesanan / tiket
enum BookingStatus {
  upcoming, // Sedang Berlangsung / Akan Datang
  completed, // Selesai
  cancelled, // Dibatalkan
  refunded, // Refund Diproses / Selesai
}
