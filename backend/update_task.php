<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->task_id) && isset($data->is_done)) {
    $task_id = (int)$data->task_id;
    $is_done = ($data->is_done == 1 || $data->is_done === true || $data->is_done == '1') ? 1 : 0;

    // 1. Ambil info deal_id dan judul tugas sebelum diupdate
    $stmt_info = $koneksi->prepare("SELECT deal_id, title FROM tasks WHERE id = ?");
    $stmt_info->bind_param("i", $task_id);
    $stmt_info->execute();
    $result_info = $stmt_info->get_result();
    $task_data = $result_info->fetch_assoc();
    $deal_id = $task_data['deal_id'] ?? 0;
    $task_title = $task_data['title'] ?? 'Tugas';
    $stmt_info->close();

    // 2. Update status tugas (INI KODE ASLIMU)
    $stmt = $koneksi->prepare("UPDATE tasks SET is_done = ? WHERE id = ?");
    $stmt->bind_param("ii", $is_done, $task_id);
    
    if ($stmt->execute()) {
        // 3. Jika tugas dicentang (is_done = 1), catat ke aktivitas
        if ($is_done == 1 && $deal_id != 0) {
            $act_title = "Taks Selesai";
            $act_desc = "$task_title telah diselesaikan.";
            $act_type = "task";
            
            $stmt_act = $koneksi->prepare("INSERT INTO activities (deal_id, title, description, icon_type) VALUES (?, ?, ?, ?)");
            $stmt_act->bind_param("isss", $deal_id, $act_title, $act_desc, $act_type);
            $stmt_act->execute();
            $stmt_act->close();
        }
        
        echo json_encode(["status" => "success", "message" => "Berhasil diupdate"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal update"]);
    }
    $stmt->close();
} else {
    echo json_encode(["status" => "error", "message" => "Data tidak lengkap"]);
}
?>