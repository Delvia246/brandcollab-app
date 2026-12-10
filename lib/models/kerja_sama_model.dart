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

  // --- TAMBAHAN BARU UNTUK SAMPLE ---
  final String sampleStatus;
  final String sampleResi;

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
    
    // --- TAMBAHAN BARU UNTUK BRIEF ---
    this.campaignDesc = '', 
    
    // --- TAMBAHAN BARU UNTUK SAMPLE (Diberi nilai default agar aman) ---
    this.sampleStatus = 'Belum Dikirim',
    this.sampleResi = '-',
  });
}