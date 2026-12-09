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
    // --- PERBAIKAN KEAMANAN 1: TYPE CASTING ---
    // Memastikan $id benar-benar angka murni
    $id = (int) $data->id;
    
    $query = "";
    if ($data->action == 'hapus') {
        $query = "DELETE FROM deals WHERE id = ?";
    } else if ($data->action == 'arsip') {
        $query = "UPDATE deals SET is_archived = 1 WHERE id = ?";
    } else {
        // Pengaman jika action tidak dikenal
        echo json_encode(["status" => "error", "message" => "Aksi tidak valid"]);
        exit;
    }

    // --- PERBAIKAN KEAMANAN 2: PREPARED STATEMENTS ---
    $stmt = $koneksi->prepare($query);
    
    if ($stmt) {
        // "i" = integer
        $stmt->bind_param("i", $id);
        
        if ($stmt->execute()) {
            echo json_encode(["status" => "success", "message" => "Aksi berhasil"]);
        } else {
            echo json_encode(["status" => "error", "message" => "Gagal memproses aksi"]);
        }
        $stmt->close();
    } else {
        echo json_encode(["status" => "error", "message" => "Prepare Error: " . $koneksi->error]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Data tidak lengkap"]);
}
?>