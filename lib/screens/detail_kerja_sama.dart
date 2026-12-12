import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; 
import 'dart:convert'; 
import 'package:shared_preferences/shared_preferences.dart'; 
import '../utils/app_colors.dart';
import '../models/kerja_sama_model.dart';

class DetailKerjaSama extends StatefulWidget {
  final KerjaSama data;

  const DetailKerjaSama({super.key, required this.data});

  @override
  State<DetailKerjaSama> createState() => _DetailKerjaSamaState();
}

class _DetailKerjaSamaState extends State<DetailKerjaSama> {
  late String _contentLink; 
  late String _contentStatus;
  late String _dealStatus; 
  
  late String _sampleStatus;
  late String _sampleResi;
  
  String _myRole = 'Kreator'; 
  
  int _currentRating = 0; 
  bool _isReviewed = false;

  // --- STATE UNTUK TAKS DINAMIS ---
  List<Map<String, dynamic>> _tasks = [];
  bool _isLoadingTasks = true;

  // --- STATE UNTUK REVISI DINAMIS ---
  List<Map<String, dynamic>> _revisions = [];
  bool _isLoadingRevisions = true;

  // --- STATE UNTUK AKTIVITAS DINAMIS ---
  List<Map<String, dynamic>> _activities = [];
  bool _isLoadingActivities = true;

  // --- STATE UNTUK PEMBAYARAN DINAMIS ---
  List<Map<String, dynamic>> _payments = [];
  bool _isLoadingPayments = true;

  @override
  void initState() {
    super.initState();
    _contentLink = widget.data.contentLink;
    _contentStatus = widget.data.contentStatus;
    _dealStatus = widget.data.status;
    
    _sampleStatus = widget.data.sampleStatus;
    _sampleResi = widget.data.sampleResi;
    
    _loadRole();
    _fetchTasks(); 
    _fetchRevisions(); 
    _fetchActivities(); 
    _fetchPayments(); // Panggil fungsi pembayaran
  }

  Future<void> _loadRole() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return; 
    setState(() {
      _myRole = prefs.getString('user_role') ?? 'Kreator';
    });
  }

  // --- FUNGSI AMBIL TAKS ---
  Future<void> _fetchTasks() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost/brandcollab-app/backend/get_tasks.php?deal_id=${widget.data.id}')
      );
      final data = jsonDecode(response.body);
      
      if (data['status'] == 'success') {
        if (mounted) {
          setState(() {
            _tasks = List<Map<String, dynamic>>.from(data['data']);
            _isLoadingTasks = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoadingTasks = false);
      }
    } catch (e) {
      debugPrint("Error fetch tasks: $e");
      if (mounted) setState(() => _isLoadingTasks = false);
    }
  }

  // --- FUNGSI AMBIL REVISI DARI DATABASE ---
  Future<void> _fetchRevisions() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost/brandcollab-app/backend/get_revisions.php?deal_id=${widget.data.id}')
      );
      final data = jsonDecode(response.body);
      
      if (data['status'] == 'success') {
        if (mounted) {
          setState(() {
            _revisions = List<Map<String, dynamic>>.from(data['data']);
            _isLoadingRevisions = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoadingRevisions = false);
      }
    } catch (e) {
      debugPrint("Error fetch revisions: $e");
      if (mounted) setState(() => _isLoadingRevisions = false);
    }
  }

  // --- FUNGSI AMBIL AKTIVITAS DARI DATABASE ---
  Future<void> _fetchActivities() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost/brandcollab-app/backend/get_activities.php?deal_id=${widget.data.id}')
      );
      final data = jsonDecode(response.body);
      
      if (data['status'] == 'success') {
        if (mounted) {
          setState(() {
            _activities = List<Map<String, dynamic>>.from(data['data']);
            _isLoadingActivities = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoadingActivities = false);
      }
    } catch (e) {
      debugPrint("Error fetch activities: $e");
      if (mounted) setState(() => _isLoadingActivities = false);
    }
  }

  // --- FUNGSI AMBIL PEMBAYARAN DARI DATABASE (DENGAN DETEKTOR) ---
  Future<void> _fetchPayments() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost/brandcollab-app/backend/get_payments.php?deal_id=${widget.data.id}')
      );
      
      // DETEKTOR: Cek di terminal VS Code apa isi responnya
      debugPrint("=== FETCH PAYMENTS ===");
      debugPrint("Deal ID: ${widget.data.id}");
      debugPrint("Response: ${response.body}");
      // ----------------------

      final data = jsonDecode(response.body);
      
      if (data['status'] == 'success') {
        if (mounted) {
          setState(() {
            _payments = List<Map<String, dynamic>>.from(data['data']);
            _isLoadingPayments = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoadingPayments = false);
      }
    } catch (e) {
      debugPrint("Error fetch payments: $e");
      if (mounted) {
        setState(() => _isLoadingPayments = false);
        // Tampilkan pesan error di layar jika gagal
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error Pembayaran: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // --- FUNGSI UBAH STATUS REVISI (OPEN <-> DONE) ---
  Future<void> _toggleRevisionStatus(int revisionId, String currentStatus) async {
    String newStatus = currentStatus.toLowerCase() == 'done' ? 'Open' : 'Done';

    setState(() {
      final index = _revisions.indexWhere((r) => r['id'].toString() == revisionId.toString());
      if (index != -1) {
        _revisions[index]['status'] = newStatus;
      }
    });

    try {
      final response = await http.post(
        Uri.parse('http://localhost/brandcollab-app/backend/update_revision_status.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "revision_id": revisionId,
          "status": newStatus,
        }),
      );

      if (response.statusCode != 200) throw Exception("Gagal koneksi");

    } catch (e) {
      debugPrint("Gagal update status revisi: $e");
      if (mounted) {
        setState(() {
          final index = _revisions.indexWhere((r) => r['id'].toString() == revisionId.toString());
          if (index != -1) {
            _revisions[index]['status'] = currentStatus;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal update status. Coba lagi.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // --- FUNGSI UPDATE TAKS (CENTANG) ---
  Future<void> _toggleTask(int taskId, bool currentStatus) async {
    setState(() {
      final index = _tasks.indexWhere((t) => t['id'].toString() == taskId.toString());
      if (index != -1) {
        _tasks[index]['is_done'] = currentStatus ? 0 : 1; 
      }
    });

    try {
      final response = await http.post(
        Uri.parse('http://localhost/brandcollab-app/backend/update_task.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "task_id": taskId,
          "is_done": currentStatus ? 0 : 1, 
        }),
      );
      
      if (response.statusCode != 200) {
        throw Exception("Gagal update server");
      }
      _fetchActivities(); 
    } catch (e) {
      debugPrint("Gagal update task: $e");
      if (mounted) {
        setState(() {
          final index = _tasks.indexWhere((t) => t['id'].toString() == taskId.toString());
          if (index != -1) {
            _tasks[index]['is_done'] = currentStatus ? 1 : 0;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal terhubung ke server. Coba lagi.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // --- FUNGSI TAMBAH TAKS (POP-UP) ---
   void _showAddTaskDialog() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController dateController = TextEditingController();
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Tambah Tugas Baru', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      hintText: 'Contoh: Rekam video...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: dateController,
                    decoration: InputDecoration(
                      hintText: 'Contoh: Besok, 10.00',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: isSubmitting ? null : () async {
                    if (titleController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Judul tugas tidak boleh kosong!'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    
                    setDialogState(() => isSubmitting = true);

                    try {
                      final response = await http.post(
                        Uri.parse('http://localhost/brandcollab-app/backend/add_task.php'),
                        headers: {"Content-Type": "application/json"},
                        body: jsonEncode({
                          "deal_id": widget.data.id,
                          "title": titleController.text.trim(),
                          "due_date": dateController.text.trim().isEmpty ? '-' : dateController.text.trim(),
                        }),
                      );

                      if (!mounted) return;
                      final data = jsonDecode(response.body);

                      if (data['status'] == 'success') {
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                        _fetchTasks(); 
                        _fetchActivities(); 
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(content: Text('Tugas berhasil ditambahkan!'), backgroundColor: Colors.green),
                          );
                        }
                      } else {
                        if (dialogContext.mounted) {
                          setDialogState(() => isSubmitting = false);
                        }
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(content: Text(data['message']), backgroundColor: Colors.red),
                          );
                        }
                      }
                    } catch (e) {
                      if (!mounted) return;
                      if (dialogContext.mounted) {
                        setDialogState(() => isSubmitting = false);
                      }
                      if (mounted) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(content: Text('Gagal terhubung ke server.'), backgroundColor: Colors.red),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  child: isSubmitting 
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Tambah', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
        );
      },
    );
  }

  // --- FUNGSI TAMBAH REVISI (POP-UP) ---
    void _showAddRevisionDialog() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController descController = TextEditingController();
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Tambah Revisi Baru', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      hintText: 'Contoh: Revisi Warna...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Deskripsi (opsional)...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: isSubmitting ? null : () async {
                    if (titleController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Judul revisi tidak boleh kosong!'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    
                    setDialogState(() => isSubmitting = true);

                    try {
                      final response = await http.post(
                        Uri.parse('http://localhost/brandcollab-app/backend/add_revision.php'),
                        headers: {"Content-Type": "application/json"},
                        body: jsonEncode({
                          "deal_id": widget.data.id,
                          "title": titleController.text.trim(),
                          "description": descController.text.trim(),
                        }),
                      );

                      if (!mounted) return;
                      final data = jsonDecode(response.body);

                      if (data['status'] == 'success') {
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                        _fetchRevisions(); 
                        _fetchActivities(); 
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(content: Text('Revisi berhasil ditambahkan!'), backgroundColor: Colors.green),
                          );
                        }
                      } else {
                        if (dialogContext.mounted) {
                          setDialogState(() => isSubmitting = false);
                        }
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(content: Text(data['message']), backgroundColor: Colors.red),
                          );
                        }
                      }
                    } catch (e) {
                      if (!mounted) return;
                      if (dialogContext.mounted) {
                        setDialogState(() => isSubmitting = false);
                      }
                      if (mounted) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(content: Text('Gagal terhubung ke server.'), backgroundColor: Colors.red),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  child: isSubmitting 
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Tambah', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
        );
      },
    );
  }

  // --- POP-UP INPUT RESI SAMPLE ---
    void _showInputResiDialog() {
    final TextEditingController statusController = TextEditingController(text: _sampleStatus == 'Belum Dikirim' ? 'Sudah Dikirim' : _sampleStatus);
    final TextEditingController resiController = TextEditingController(text: _sampleResi == '-' ? '' : _sampleResi);
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Kirim Sample', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: statusController,
                    decoration: InputDecoration(
                      labelText: 'Status Pengiriman',
                      hintText: 'Contoh: Sudah Dikirim',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: resiController,
                    decoration: InputDecoration(
                      labelText: 'Nomor Resi',
                      hintText: 'Contoh: JNE123456',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: isSubmitting ? null : () async {
                    if (statusController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Status tidak boleh kosong!'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    
                    setDialogState(() => isSubmitting = true);

                    try {
                      final response = await http.post(
                        Uri.parse('http://localhost/brandcollab-app/backend/update_sample.php'),
                        headers: {"Content-Type": "application/json"},
                        body: jsonEncode({
                          "deal_id": widget.data.id,
                          "sample_status": statusController.text.trim(),
                          "sample_resi": resiController.text.trim().isEmpty ? '-' : resiController.text.trim(),
                        }),
                      );

                      if (!mounted) return;
                      final data = jsonDecode(response.body);

                      if (data['status'] == 'success') {
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                        setState(() {
                          _sampleStatus = statusController.text.trim();
                          _sampleResi = resiController.text.trim().isEmpty ? '-' : resiController.text.trim();
                        });
                        _fetchActivities(); 
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(content: Text('Data sample berhasil diupdate!'), backgroundColor: Colors.green),
                          );
                        }
                      } else {
                        if (dialogContext.mounted) {
                          setDialogState(() => isSubmitting = false);
                        }
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(content: Text(data['message']), backgroundColor: Colors.red),
                          );
                        }
                      }
                    } catch (e) {
                      if (!mounted) return;
                      if (dialogContext.mounted) {
                        setDialogState(() => isSubmitting = false);
                      }
                      if (mounted) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(content: Text('Gagal terhubung ke server.'), backgroundColor: Colors.red),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  child: isSubmitting 
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Simpan', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
        );
      },
    );
  }

  // --- FUNGSI RATING ---
  void _showRatingDialog() {
    if (!mounted) return; 
    int tempRating = _currentRating == 0 ? 5 : _currentRating;
    TextEditingController commentController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Beri Rating & Ulasan', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Bagaimana pengalaman kerja samamu?', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < tempRating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 36,
                        ),
                        onPressed: () {
                          setDialogState(() => tempRating = index + 1);
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: commentController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Tulis ulasanmu di sini (opsional)...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext); 
                    }
                    await _submitReview(tempRating, commentController.text);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  child: const Text('Kirim Ulasan', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
        );
      },
    );
  }

  Future<void> _submitReview(int rating, String comment) async {
    if (!mounted) return; 
    showDialog(context: context, barrierDismissible: false, builder: (c) => const Center(child: CircularProgressIndicator(color: AppColors.primary)));
    
    final prefs = await SharedPreferences.getInstance();
    int userId = prefs.getInt('user_id') ?? 1;

    try {
      final response = await http.post(
        Uri.parse('http://localhost/brandcollab-app/backend/submit_review.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "deal_id": widget.data.id,
          "reviewer_id": userId,
          "rating": rating,
          "comment": comment,
        }),
      );

      if (!mounted) return;
      Navigator.pop(context); 

      final data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        setState(() {
          _currentRating = rating;
          _isReviewed = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Terima kasih atas ulasanmu!'), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message']), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal terhubung ke server.'), backgroundColor: Colors.red),
      );
    }
  }

  // --- FUNGSI SUBMIT KONTEN ---
    Future<void> _submitContentLink(int dealId) async {
    final TextEditingController linkController = TextEditingController();
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder( 
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Submit Link Konten', style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Masukkan link postingan TikTok/Instagram kamu:', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: linkController,
                    decoration: InputDecoration(
                      hintText: 'https://...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.link),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: isSubmitting ? null : () async {
                    String url = linkController.text.trim();
                    if (url.isEmpty || !url.startsWith('http')) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Link tidak valid! Harus dimulai dengan http/https'), backgroundColor: Colors.red),
                      );
                      return;
                    }

                    setStateDialog(() => isSubmitting = true); 

                    try {
                      final response = await http.post(
                        Uri.parse('http://localhost/brandcollab-app/backend/submit_content.php'),
                        headers: {"Content-Type": "application/json"},
                        body: jsonEncode({
                          "deal_id": dealId,
                          "content_link": url,
                        }),
                      );

                      if (!mounted) return; 

                      final data = jsonDecode(response.body);
                      
                      if (data['status'] == 'success') {
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext); 
                        }
                        setState(() {
                          _contentLink = url;
                          _contentStatus = 'Menunggu Review';
                        });
                        _fetchActivities();
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(content: Text('Link berhasil disubmit!'), backgroundColor: Colors.green),
                          );
                        }
                      } else {
                        if (dialogContext.mounted) {
                          setStateDialog(() => isSubmitting = false);
                        }
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(content: Text(data['message']), backgroundColor: Colors.red),
                          );
                        }
                      }
                    } catch (e) {
                      if (!mounted) return; 
                      if (dialogContext.mounted) {
                        setStateDialog(() => isSubmitting = false);
                      }
                      if (mounted) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(content: Text('Gagal terhubung ke server.'), backgroundColor: Colors.red),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: isSubmitting 
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Submit', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
        );
      },
    );
  }

  Future<void> _reviewContent(int dealId, String action) async {
    if (!mounted) return; 
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
    );

    try {
      final response = await http.post(
        Uri.parse('http://localhost/brandcollab-app/backend/review_content.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "deal_id": dealId,
          "action": action, 
        }),
      );

      if (!mounted) return;
      Navigator.pop(context); 

      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        setState(() {
          if (action == 'approve') {
            _contentStatus = 'Disetujui';
          } else {
            _contentStatus = 'Revisi';
          }
        });
        _fetchActivities();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message']), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message']), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal terhubung ke server.'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _completeDeal(int dealId) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tandai Selesai?'),
        content: const Text('Kerja sama ini akan dipindahkan ke tab Arsip. Pastikan semua urusan sudah beres ya.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true), 
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Ya, Selesai', style: TextStyle(color: Colors.white))
          ),
        ],
      )
    );

    if (confirm != true) return;
    if (!mounted) return; 

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
    );

    try {
      final response = await http.post(
        Uri.parse('http://localhost/brandcollab-app/backend/complete_deal.php'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"deal_id": dealId}),
      );

      if (!mounted) return;
      Navigator.pop(context);

      final data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        setState(() {
          _dealStatus = 'Selesai';
        });
        _showRatingDialog(); 
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message']), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal terhubung ke server.'), backgroundColor: Colors.red),
      );
    }
  }

  // --- POP-UP CATAT PEMBAYARAN (SUDAH BERFUNGSI) ---
    void _showCatatPembayaran(BuildContext context) {
    final TextEditingController amountController = TextEditingController();
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.primaryLight, 
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 20),
                  const Text('Catat Pembayaran', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  const SizedBox(height: 24),
                  const Text('Nominal*', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 14)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixText: 'Rp  |  ',
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSubmitting ? null : () async {
                        String amountText = amountController.text.trim();
                        if (amountText.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Nominal tidak boleh kosong!'), backgroundColor: Colors.red),
                          );
                          return;
                        }
                        
                        double? amount = double.tryParse(amountText);
                        if (amount == null || amount <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Nominal tidak valid!'), backgroundColor: Colors.red),
                          );
                          return;
                        }

                        setModalState(() => isSubmitting = true);

                        try {
                          final response = await http.post(
                            Uri.parse('http://localhost/brandcollab-app/backend/add_payment.php'),
                            headers: {"Content-Type": "application/json"},
                            body: jsonEncode({
                              "deal_id": widget.data.id,
                              "amount": amount,
                            }),
                          );

                          if (!mounted) return;
                          if (modalContext.mounted) {
                            Navigator.pop(modalContext); 
                          }
                          
                          final data = jsonDecode(response.body);
                          if (data['status'] == 'success') {
                            _fetchPayments(); 
                            _fetchActivities(); 
                            if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                const SnackBar(content: Text('Pembayaran berhasil dicatat!'), backgroundColor: Colors.green),
                              );
                            }
                          } else {
                            if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(content: Text(data['message']), backgroundColor: Colors.red),
                              );
                            }
                          }
                        } catch (e) {
                          if (!mounted) return;
                          if (modalContext.mounted) {
                            setModalState(() => isSubmitting = false);
                          }
                          if (mounted) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(content: Text('Gagal terhubung ke server.'), backgroundColor: Colors.red),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isSubmitting 
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Simpan dan tandai lunas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          }
        );
      },
    );
  }

  void _showColekWA(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              const Text('Colek Nata', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
              const SizedBox(height: 8),
              const Text('Pesan ini akan dikirim ke WhatsApp', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(16)),
                child: const Text(
                  '"Halo kak Nata, aku udah selesai nih revisi video untuk Glow Lab. Aku udah kirim draft-nya ke email dan Google Drive ya. Mohon dicek, kalau udah oke aku bisa langsung posting sesuai jadwal. Makasih kak!"',
                  style: TextStyle(fontSize: 13, color: AppColors.textPrimary, height: 1.5),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.chat),
                  label: const Text('Buka WhatsApp', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366), 
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Salin pesan', style: TextStyle(color: AppColors.textSecondary)),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 8, 
      child: Scaffold(
        backgroundColor: AppColors.background, 
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: AppColors.textSecondary, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.data.brandName, style: const TextStyle(color: AppColors.primary, fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Serif')),
              Text(widget.data.campaignName, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.chat_bubble_outline, color: AppColors.primary),
              onPressed: () => _showColekWA(context),
            ),
            IconButton(
              icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
              onPressed: () {},
            )
          ],
          bottom: TabBar(
            isScrollable: true,
            labelColor: AppColors.textPrimary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            indicatorWeight: 2,
            tabAlignment: TabAlignment.start,
            tabs: const [
              Tab(text: 'Ringkasan'),
              Tab(text: 'Brief'),
              Tab(text: 'Sample'),
              Tab(text: 'Taks'), 
              Tab(text: 'Revisi'), 
              Tab(text: 'Konten'), 
              Tab(text: 'Pembayaran'), 
              Tab(text: 'Aktivitas'),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _dealStatus == 'Selesai' ? Colors.grey.shade300 : AppColors.mintGreen, 
                          borderRadius: BorderRadius.circular(6)
                        ),
                        child: Text(
                          _dealStatus, 
                          style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)
                        ),
                      ),
                      const Text('40%', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(flex: 1, child: Container(height: 4, color: AppColors.primary)),
                      const SizedBox(width: 4),
                      Expanded(flex: 1, child: Container(height: 4, color: AppColors.primary)),
                      const SizedBox(width: 4),
                      Expanded(flex: 1, child: Container(height: 4, color: AppColors.softYellow)),
                      const SizedBox(width: 4),
                      Expanded(flex: 1, child: Container(height: 4, color: AppColors.border)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.upload_file, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('BERIKUTNYA . HARI INI 18.00', style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                              SizedBox(height: 4),
                              Text('Upload draft Tiktok 1', style: TextStyle(fontSize: 14, color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                              Text('Bola di kamu', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary, 
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          child: const Text('Buka'),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildTabRingkasan(), 
                  _buildTabBrief(),     
                  _buildTabSample(),    
                  _buildTabTaks(),      
                  _buildTabRevisi(),    
                  _buildTabKonten(),    
                  _buildTabPembayaran(),
                  _buildTabAktivitas(), 
                ],
              ),
            ),
          ],
        ),
        
        bottomNavigationBar: (_dealStatus != 'Selesai' && _contentStatus == 'Disetujui' && _myRole == 'Brand') 
          ? Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: () => _completeDeal(widget.data.id),
                    icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                    label: const Text('Tandai Selesai', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ),
            )
          : null,
      ),
    );
  }

  Widget _buildTabRingkasan() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (_dealStatus == 'Selesai') ...[
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
            ),
            child: Column(
              children: [
                const Text('Kerja Sama Telah Selesai', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return Icon(
                      index < _currentRating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 30,
                    );
                  }),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _showRatingDialog(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isReviewed ? Colors.grey : AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(_isReviewed ? 'Ubah Ulasan' : 'Beri Rating & Ulasan', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                )
              ],
            ),
          )
        ],

        const Text('Info kerja sama', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Brand', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  Text(widget.data.brandName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Campaign', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  Text(widget.data.campaignName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Nilai Fee', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  const Text('Rp 3.500.000', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildTabBrief() {
    String isiBrief = widget.data.campaignDesc;
    if (isiBrief.isEmpty || isiBrief == 'null') {
      isiBrief = 'Belum ada detail brief untuk campaign ini.';
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Campaign Brief', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white, 
            borderRadius: BorderRadius.circular(12), 
            border: Border.all(color: AppColors.border)
          ),
          child: Text(
            isiBrief,
            style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, height: 1.6),
          ),
        ),
      ],
    );
  }

  Widget _buildTabSample() {
    bool isShipped = _sampleStatus.toLowerCase() != 'belum dikirim' && _sampleStatus != 'null' && _sampleStatus.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Status Sample Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white, 
            borderRadius: BorderRadius.circular(12), 
            border: Border.all(color: AppColors.border)
          ),
          child: Column(
            children: [
              Icon(
                isShipped ? Icons.local_shipping : Icons.inventory_2_outlined, 
                size: 50, 
                color: isShipped ? AppColors.mintGreen : Colors.grey,
              ),
              const SizedBox(height: 16),
              
              Text(
                _sampleStatus, 
                style: TextStyle(
                  fontSize: 16, 
                  fontWeight: FontWeight.bold,
                  color: isShipped ? AppColors.primary : Colors.grey
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                isShipped ? 'Nomor Resi: $_sampleResi' : 'Brand belum mengirimkan sample untuk campaign ini.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
        
        // TOMBOL INI MUNCUL UNTUK SEMUA ROLE (TES)
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: _showInputResiDialog,
            icon: const Icon(Icons.edit_location_alt, color: Colors.white),
            label: const Text('Input / Update Resi', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabTaks() {
    if (_isLoadingTasks) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (_tasks.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text('Belum ada tugas untuk kerja sama ini.', style: TextStyle(color: AppColors.textSecondary)),
            ),
          )
        else
          ..._tasks.map((task) {
            bool isDone = (task['is_done'] == 1 || task['is_done'] == '1' || task['is_done'] == true);
            int taskId = int.tryParse(task['id'].toString()) ?? 0;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _toggleTask(taskId, isDone),
                    child: Icon(
                      isDone ? Icons.check_circle : Icons.radio_button_unchecked, 
                      color: isDone ? AppColors.mintGreen : AppColors.border, 
                      size: 24
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task['title'] ?? 'Tugas', 
                          style: TextStyle(
                            fontWeight: FontWeight.bold, 
                            decoration: isDone ? TextDecoration.lineThrough : null, 
                            color: isDone ? AppColors.textSecondary : AppColors.textPrimary
                          )
                        ),
                        Text(task['due_date'] ?? task['date'] ?? '-', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  )
                ],
              ),
            );
          }),
          
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: _showAddTaskDialog,
            icon: const Icon(Icons.add_task, color: AppColors.primary),
            label: const Text('Tambah Tugas Baru', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.primary, width: 2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabRevisi() {
    if (_isLoadingRevisions) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (_revisions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text('Belum ada revisi untuk kerja sama ini.', style: TextStyle(color: AppColors.textSecondary)),
            ),
          )
        else
          ..._revisions.map((rev) {
            int revId = int.tryParse(rev['id'].toString()) ?? 0;
            String status = rev['status'] ?? 'Open';
            Color statusColor = status.toLowerCase() == 'done' ? AppColors.mintGreen : AppColors.softYellow;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(rev['title'] ?? 'Revisi', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 4),
                        Text(rev['description'] ?? '-', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _toggleRevisionStatus(revId, status),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(8)),
                      child: Text(status, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            );
          }),

        const SizedBox(height: 16),
        
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: _showAddRevisionDialog,
            icon: const Icon(Icons.add_comment, color: AppColors.primary),
            label: const Text('Tambah Revisi Baru', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.primary, width: 2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabKonten() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (_myRole == 'Kreator') ...[
          if (_contentStatus == 'Belum Submit' || _contentStatus == 'Revisi') ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _contentStatus == 'Revisi' ? Colors.orange.withValues(alpha: 0.1) : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _contentStatus == 'Revisi' ? Colors.orange.withValues(alpha: 0.5) : AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  Icon(
                    _contentStatus == 'Revisi' ? Icons.warning_amber_rounded : Icons.cloud_upload_outlined, 
                    size: 50, 
                    color: _contentStatus == 'Revisi' ? Colors.orange : AppColors.primary
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _contentStatus == 'Revisi' ? 'Brand meminta revisi' : 'Belum ada konten yang disubmit',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _contentStatus == 'Revisi' 
                      ? 'Silakan perbaiki konten sesuai catatan Brand, lalu submit ulang link-nya.'
                      : 'Silakan submit link postingan TikTok/Instagram kamu agar bisa direview oleh Brand.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _submitContentLink(widget.data.id), 
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _contentStatus == 'Revisi' ? Colors.orange : AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        _contentStatus == 'Revisi' ? 'Upload Link Revisi' : 'Upload Link Konten', 
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)
                      ),
                    ),
                  ),
                ],
              ),
            )
          ] else if (_contentStatus == 'Menunggu Review') ...[
            _buildKontenItem('Konten Kerja Sama', _contentLink, _contentStatus),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.softYellow.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(12)),
              child: const Row(
                children: [
                  Icon(Icons.hourglass_empty, color: Colors.orange),
                  SizedBox(width: 12),
                  Expanded(child: Text('Menunggu review dari Brand...', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            )
          ] else ...[
            _buildKontenItem('Konten Kerja Sama (Disetujui)', _contentLink, _contentStatus),
          ]
        ]
        else if (_myRole == 'Brand') ...[
          if (_contentStatus == 'Menunggu Review') ...[
            _buildKontenItem('Konten Kerja Sama', _contentLink, _contentStatus),
            const SizedBox(height: 20),
            const Text('Review Konten:', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _reviewContent(widget.data.id, 'revision'),
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    label: const Text('Minta Revisi', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Colors.orange),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _reviewContent(widget.data.id, 'approve'),
                    icon: const Icon(Icons.check, color: Colors.white),
                    label: const Text('Setujui', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            )
          ] else if (_contentStatus == 'Disetujui') ...[
            _buildKontenItem('Konten Kerja Sama (Disetujui)', _contentLink, _contentStatus),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.mintGreen.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(12)),
              child: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green),
                  SizedBox(width: 12),
                  Expanded(child: Text('Konten telah disetujui.', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            )
          ] else ...[
            _buildKontenItem('Konten Kerja Sama', _contentLink, _contentStatus),
            const SizedBox(height: 16),
            const Center(child: Text('Kreator belum mengirimkan konten.', style: TextStyle(color: Colors.grey))),
          ]
        ]
      ],
    );
  }

  Widget _buildKontenItem(String title, String link, String status) {
    List<String> links = link.split(',').map((e) => e.trim()).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(
                status, 
                style: TextStyle(
                  fontSize: 11, 
                  color: status == 'Menunggu Review' ? Colors.orange : (status == 'Disetujui' ? AppColors.mintGreen : AppColors.primary), 
                  fontWeight: FontWeight.bold
                )
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...links.map((singleLink) {
            if (singleLink.isEmpty) return const SizedBox.shrink();
            
            bool isTiktok = singleLink.contains('tiktok');
            bool isIg = singleLink.contains('instagram');
            
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border)
              ),
              child: Row(
                children: [
                  Icon(
                    isTiktok ? Icons.music_note : (isIg ? Icons.camera_alt : Icons.link), 
                    size: 18, 
                    color: AppColors.textSecondary
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      singleLink, 
                      style: const TextStyle(fontSize: 12, color: Colors.blue, decoration: TextDecoration.underline), 
                      overflow: TextOverflow.ellipsis
                    )
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // --- TAB PEMBAYARAN DINAMIS ---
  Widget _buildTabPembayaran() {
    if (_isLoadingPayments) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    return Column(
      children: [
        Expanded(
          child: _payments.isEmpty
              ? const Center(child: Text('Belum ada data pembayaran.', style: TextStyle(color: AppColors.textSecondary)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _payments.length,
                  itemBuilder: (context, index) {
                    final pay = _payments[index];
                    
                    double amount = double.tryParse(pay['amount'].toString()) ?? 0.0;
                    String formattedAmount = "Rp ${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
                    
                    String status = pay['status'] ?? 'Pending';
                    Color statusColor = AppColors.softYellow;
                    if (status.toLowerCase() == 'lunas') statusColor = AppColors.mintGreen;
                    if (status.toLowerCase() == 'gagal') statusColor = Colors.red.shade200;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Order ID: ${pay['midtrans_order_id'] ?? '-'}", 
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(formattedAmount, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(8)),
                            child: Text(status, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _showCatatPembayaran(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Catat Pembayaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        )
      ],
    );
  }

  Widget _buildTabAktivitas() {
    if (_isLoadingActivities) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        if (_activities.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text('Belum ada aktivitas untuk kerja sama ini.', style: TextStyle(color: AppColors.textSecondary)),
            ),
          )
        else
          ..._activities.map((act) {
            IconData iconData = Icons.history;
            Color iconBgColor = AppColors.primary;
            String type = act['icon_type'] ?? 'task';

            if (type == 'task') {
              iconData = Icons.check;
              iconBgColor = AppColors.mintGreen;
            } else if (type == 'sample') {
              iconData = Icons.local_shipping;
              iconBgColor = Colors.blue;
            } else if (type == 'revision') {
              iconData = Icons.edit;
              iconBgColor = Colors.orange;
            } else if (type == 'payment') {
              iconData = Icons.receipt_long;
              iconBgColor = Colors.purple;
            }

            String timeString = act['created_at'] ?? '';
            if (timeString.length >= 16) {
              timeString = timeString.substring(0, 16); 
            }

            return _buildTimelineItem(
              title: act['title'] ?? 'Aktivitas',
              desc: act['description'] ?? '-',
              time: timeString,
              color: iconBgColor,
              icon: iconData,
              iconColor: Colors.white,
              isLast: act == _activities.last,
            );
          }),
      ],
    );
  }

  Widget _buildTimelineItem({required String title, required String desc, required String time, required Color color, required IconData icon, required Color iconColor, bool isLast = false}) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(width: 36, height: 36, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)), child: Icon(icon, size: 18, color: iconColor)),
              if (!isLast) Expanded(child: Container(width: 2, color: AppColors.border)),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24.0, top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary)),
                      Text(time, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(desc, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4)),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}