class KerjaSama {
  final int id; // <-- TAMBAHAN: Agar bisa mengirim ID ke database
  final String brandName;
  final String campaignName;
  final String platform;
  final String status; 
  final double progress; 
  final String deadline;
  final String paymentStatus; 

  KerjaSama({
    required this.id, // <-- TAMBAHAN
    required this.brandName,
    required this.campaignName,
    required this.platform,
    required this.status,
    required this.progress,
    required this.deadline,
    required this.paymentStatus,
  });
}