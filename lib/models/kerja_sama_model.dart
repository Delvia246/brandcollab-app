class KerjaSama {
  final int id; 
  final String brandName;
  final String campaignName;
  final String platform;
  final String status; 
  final double progress; 
  final String deadline;
  final String paymentStatus; 
  final String contentLink;
  final String contentStatus;
  
  // --- TAMBAHAN BARU UNTUK BRIEF ---
  final String campaignDesc; 

  KerjaSama({
    required this.id, 
    required this.brandName,
    required this.campaignName,
    required this.platform,
    required this.status,
    required this.progress,
    required this.deadline,
    required this.paymentStatus,
    this.contentLink = '',
    this.contentStatus = 'Belum Submit',
    
    // --- TAMBAHAN BARU UNTUK BRIEF (Diberi default '' agar aman tidak error) ---
    this.campaignDesc = '', 
  });
}