<?php
// --- PERBAIKAN CORS UNTUK FLUTTER WEB ---
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }
// ----------------------------------------

include 'koneksi.php'; 

// Ambil data mentah dari Flutter
$json = file_get_contents("php://input");
$data = json_decode($json);

// 1. Cek apakah JSON dari Flutter valid
if ($data === null) {
    echo json_encode(["status" => "error", "message" => "Format JSON tidak valid / kosong"]);
    exit();
}

if (!empty($data->task_id) && isset($data->is_done)) {
    $task_id = (int)$data->task_id;
    
    // Pastikan nilai yang masuk dikonversi menjadi 1 atau 0
    $is_done = ($data->is_done == 1 || $data->is_done === true || $data->is_done == '1') ? 1 : 0;

    $stmt = $koneksi->prepare("UPDATE tasks SET is_done = ? WHERE id = ?");
    
    // 2. Cek apakah query SQL valid (misal nama tabel/kolom salah)
    if ($stmt === false) {
        echo json_encode(["status" => "error", "message" => "Query Error: " . $koneksi->error]);
        exit();
    }

    $stmt->bind_param("ii", $is_done, $task_id);
    
    if ($stmt->execute()) {
        // 3. Kirim balik data yang berhasil diupdate untuk bukti
        echo json_encode([
            "status" => "success",
            "message" => "Berhasil diupdate",
            "id_diupdate" => $task_id,
            "status_baru" => $is_done
        ]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal eksekusi: " . $stmt->error]);
    }
} else {
    // 4. Jika data tidak lengkap, beritahu data apa yang sebenarnya diterima PHP
    echo json_encode([
        "status" => "error", 
        "message" => "Data tidak lengkap",
        "data_yang_diterima" => $data
    ]);
}
?>