<?php
// --- HEADER CORS ---
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS, PUT, DELETE");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }
// -------------------

include 'koneksi.php';

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->id) && !empty($data->action)) {
    $id = $data->id;
    
    if ($data->action == 'hapus') {
        $query = "DELETE FROM deals WHERE id = '$id'";
    } else if ($data->action == 'arsip') {
        $query = "UPDATE deals SET is_archived = 1 WHERE id = '$id'";
    }

    if (mysqli_query($koneksi, $query)) {
        echo json_encode(["status" => "success", "message" => "Aksi berhasil"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal memproses aksi"]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Data tidak lengkap"]);
}
?>