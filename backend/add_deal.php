<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");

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