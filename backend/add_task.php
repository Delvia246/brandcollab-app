<?php
// --- PERBAIKAN CORS UNTUK FLUTTER WEB ---
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }
// ----------------------------------------

include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->deal_id) && !empty($data->title)) {
    $deal_id = (int) $data->deal_id;
    $title = $data->title;
    $due_date = !empty($data->due_date) ? $data->due_date : '-';

    // Insert ke tabel tasks dengan Prepared Statement
    $stmt = $koneksi->prepare("INSERT INTO tasks (deal_id, title, due_date) VALUES (?, ?, ?)");
    $stmt->bind_param("iss", $deal_id, $title, $due_date);
    
    if ($stmt->execute()) {
        echo json_encode(["status" => "success", "message" => "Tugas berhasil ditambahkan"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal menambahkan tugas: " . $stmt->error]);
    }
    $stmt->close();
} else {
    echo json_encode(["status" => "error", "message" => "Judul tugas wajib diisi!"]);
}
?>