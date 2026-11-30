class KerjaSama {
  final String brandName;
  final String campaignName;
  final String platform;
  final String status; // e.g. "Berjalan", "Selesai"
  final double progress; // 0.0 sampai 1.0
  final String deadline;
  final String paymentStatus; // e.g. "Lunas", "DP 50%"

  KerjaSama({
    required this.brandName,
    required this.campaignName,
    required this.platform,
    required this.status,
    required this.progress,
    required this.deadline,
    required this.paymentStatus,
  });
}