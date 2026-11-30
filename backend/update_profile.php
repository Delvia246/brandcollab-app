<?php
// --- HEADER CORS ---
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
header("Content-Type: application/json; charset=UTF-8");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->id) && !empty($data->nama_lengkap)) {
    $id = $data->id;
    $nama = mysqli_real_escape_string($koneksi, $data->nama_lengkap);
    $username = mysqli_real_escape_string($koneksi, $data->username);
    // Catatan: Di tabel kamu belum ada kolom 'bio'. Kita pakai 'niche' sebagai gantinya.
    $bio = mysqli_real_escape_string($koneksi, $data->bio ?? ''); 

    // Query update data user
    $query = "UPDATE users SET nama_lengkap = '$nama', username = '$username', niche = '$bio' WHERE id = '$id'";
    
    if (mysqli_query($koneksi, $query)) {
        echo json_encode(["status" => "success", "message" => "Profil berhasil diperbarui"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal update database: " . mysqli_error($koneksi)]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Data tidak lengkap"]);
}
?>