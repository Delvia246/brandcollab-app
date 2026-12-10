<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->deal_id) && !empty($data->sample_status)) {
    $deal_id = (int) $data->deal_id;
    $sample_status = $data->sample_status;
    $sample_resi = !empty($data->sample_resi) ? $data->sample_resi : '-';

    $stmt = $koneksi->prepare("UPDATE deals SET sample_status = ?, sample_resi = ? WHERE id = ?");
    $stmt->bind_param("ssi", $sample_status, $sample_resi, $deal_id);
    
    if ($stmt->execute()) {
        echo json_encode(["status" => "success", "message" => "Data sample berhasil diupdate"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal update sample: " . $stmt->error]);
    }
    $stmt->close();
} else {
    echo json_encode(["status" => "error", "message" => "Data tidak lengkap"]);
}
?>