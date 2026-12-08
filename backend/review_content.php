<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->deal_id) && !empty($data->action)) {
    $deal_id = mysqli_real_escape_string($koneksi, $data->deal_id);
    $action = mysqli_real_escape_string($koneksi, $data->action);

    // Tentukan status baru berdasarkan aksi dari Brand
    if ($action == 'approve') {
        $new_status = 'Disetujui';
        $message = "Konten berhasil disetujui!";
    } else if ($action == 'revision') {
        $new_status = 'Revisi';
        $message = "Revisi telah diminta ke Kreator.";
    } else {
        echo json_encode(["status" => "error", "message" => "Aksi tidak valid!"]);
        exit;
    }

    // Update status di database
    $query = "UPDATE deals SET content_status = '$new_status' WHERE id = '$deal_id'";
    
    if (mysqli_query($koneksi, $query)) {
        echo json_encode(["status" => "success", "message" => $message]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal update status: " . mysqli_error($koneksi)]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Deal ID dan Aksi wajib diisi!"]);
}
?>