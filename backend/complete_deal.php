<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->deal_id)) {
    $deal_id = mysqli_real_escape_string($koneksi, $data->deal_id);

    // Ubah status menjadi Selesai
    $query = "UPDATE deals SET status = 'Selesai' WHERE id = '$deal_id'";
    
    if (mysqli_query($koneksi, $query)) {
        echo json_encode(["status" => "success", "message" => "Kerja sama berhasil diselesaikan!"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal menyelesaikan kerja sama: " . mysqli_error($koneksi)]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Deal ID wajib diisi!"]);
}
?>