<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->task_id) && isset($data->is_done)) {
    $task_id = (int)$data->task_id;
    $is_done = $data->is_done ? 1 : 0; // Konversi boolean ke 1/0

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