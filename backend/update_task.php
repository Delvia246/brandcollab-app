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

if (!empty($data->task_id) && isset($data->is_done)) {
    $task_id = (int)$data->task_id;
    
    // Pastikan nilai yang masuk dikonversi menjadi 1 atau 0
    $is_done = ($data->is_done == 1 || $data->is_done === true || $data->is_done == '1') ? 1 : 0;

    $stmt = $koneksi->prepare("UPDATE tasks SET is_done = ? WHERE id = ?");
    $stmt->bind_param("ii", $is_done, $task_id);
    
    if ($stmt->execute()) {
        echo json_encode(["status" => "success"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal update"]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Data tidak lengkap"]);
}
?>