<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->deal_id)) {
    // --- PERBAIKAN KEAMANAN 1: TYPE CASTING ---
    // Memastikan $deal_id murni berupa angka, bukan teks atau kode jahat
    $deal_id = (int) $data->deal_id;

    // --- PERBAIKAN KEAMANAN 2: PREPARED STATEMENTS ---
    // Ubah status menjadi Selesai menggunakan parameter (?) agar aman
    $query = "UPDATE deals SET status = 'Selesai' WHERE id = ?";
    $stmt = $koneksi->prepare($query);
    
    if ($stmt) {
        // "i" berarti integer (angka)
        $stmt->bind_param("i", $deal_id);
        
        if ($stmt->execute()) {
            echo json_encode(["status" => "success", "message" => "Kerja sama berhasil diselesaikan!"]);
        } else {
            echo json_encode(["status" => "error", "message" => "Gagal menyelesaikan kerja sama: " . $stmt->error]);
        }
        $stmt->close();
    } else {
        echo json_encode(["status" => "error", "message" => "Prepare Error: " . $koneksi->error]);
    }
    
} else {
    echo json_encode(["status" => "error", "message" => "Deal ID wajib diisi!"]);
}
?>