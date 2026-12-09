<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->deal_id) && !empty($data->action)) {
    // --- PERBAIKAN KEAMANAN 1: TYPE CASTING ---
    // Memastikan $deal_id benar-benar angka
    $deal_id = (int) $data->deal_id;
    $action = $data->action;

    // Tentukan status baru berdasarkan aksi dari Brand (KODE ASLIMU TETAP UTUH)
    if ($action === 'approve') {
        $new_status = 'Disetujui';
        $message = "Konten berhasil disetujui!";
    } else if ($action === 'revision') {
        $new_status = 'Revisi';
        $message = "Revisi telah diminta ke Kreator.";
    } else {
        echo json_encode(["status" => "error", "message" => "Aksi tidak valid!"]);
        exit;
    }

    // --- PERBAIKAN KEAMANAN 2: PREPARED STATEMENTS ---
    // Memisahkan query dengan data inputan
    $query = "UPDATE deals SET content_status = ? WHERE id = ?";
    $stmt = $koneksi->prepare($query);
    
    if ($stmt) {
        // "s" = string ($new_status), "i" = integer ($deal_id)
        $stmt->bind_param("si", $new_status, $deal_id);
        
        if ($stmt->execute()) {
            echo json_encode(["status" => "success", "message" => $message]);
        } else {
            echo json_encode(["status" => "error", "message" => "Gagal update status: " . $stmt->error]);
        }
        $stmt->close();
    } else {
        echo json_encode(["status" => "error", "message" => "Prepare Error: " . $koneksi->error]);
    }
    
} else {
    echo json_encode(["status" => "error", "message" => "Deal ID dan Aksi wajib diisi!"]);
}
?>