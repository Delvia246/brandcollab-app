<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->deal_id) && !empty($data->title)) {
    $deal_id = (int) $data->deal_id;
    $title = $data->title;
    $description = !empty($data->description) ? $data->description : '-';
    $status = 'Open'; // Revisi baru otomatis berstatus Open

    $stmt = $koneksi->prepare("INSERT INTO revisions (deal_id, title, description, status) VALUES (?, ?, ?, ?)");
    $stmt->bind_param("isss", $deal_id, $title, $description, $status);
    
    if ($stmt->execute()) {
        echo json_encode(["status" => "success", "message" => "Revisi berhasil ditambahkan"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal menambahkan revisi: " . $stmt->error]);
    }
    $stmt->close();
} else {
    echo json_encode(["status" => "error", "message" => "Judul revisi wajib diisi!"]);
}
?>