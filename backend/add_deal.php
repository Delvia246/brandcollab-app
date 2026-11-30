<?php
// --- PERBAIKAN CORS DIMULAI DI SINI ---
// Izinkan akses dari mana saja (untuk development)
header("Access-Control-Allow-Origin: *");
// Izinkan metode POST, GET, dan OPTIONS
header("Access-Control-Allow-Methods: POST, GET, OPTIONS, PUT, DELETE");
// Izinkan header Content-Type
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
header("Content-Type: application/json; charset=UTF-8");

// Tangani preflight request (OPTIONS) yang dikirim browser sebelum POST
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}
// --- PERBAIKAN CORS SELESAI ---

// Pastikan file koneksi.php kamu sudah benar
include 'koneksi.php'; 

// Tangkap data JSON yang dikirim dari Flutter
$data = json_decode(file_get_contents("php://input"));

// Cek apakah data penting tidak kosong
if (!empty($data->brand_name) && !empty($data->campaign_name)) {
    
    $brand_name = mysqli_real_escape_string($koneksi, $data->brand_name);
    $campaign_name = mysqli_real_escape_string($koneksi, $data->campaign_name);
    $platform = mysqli_real_escape_string($koneksi, $data->platform ?? 'TikTok');
    $deadline = mysqli_real_escape_string($koneksi, $data->deadline ?? '-');
    $payment_amount = mysqli_real_escape_string($koneksi, $data->payment_amount ?? 'Rp 0');
    
    // Query untuk menyimpan data ke tabel deals
    $query = "INSERT INTO deals (user_id, brand_name, campaign_name, platform, status, payment_status, payment_amount, progress_step, deadline, is_archived) 
              VALUES ('1', '$brand_name', '$campaign_name', '$platform', 'Berjalan', 'Menunggu', '$payment_amount', 0, '$deadline', 0)";
    
    if (mysqli_query($koneksi, $query)) {
        echo json_encode(["status" => "success", "message" => "Kerja sama berhasil ditambahkan"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal menyimpan ke database: " . mysqli_error($koneksi)]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Nama Brand dan Campaign wajib diisi!"]);
}
?>