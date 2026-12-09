<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->deal_id) && !empty($data->reviewer_id) && !empty($data->rating)) {
    
    // --- PERBAIKAN KEAMANAN 1: TYPE CASTING ---
    // Memastikan input benar-benar angka (Integer), bukan teks/kode jahat
    $deal_id = (int) $data->deal_id;
    $reviewer_id = (int) $data->reviewer_id;
    $rating = (int) $data->rating;
    $comment = $data->comment ?? ''; 

    // --- PERBAIKAN KEAMANAN 2: PREPARED STATEMENTS UNTUK CEK DATA ---
    $checkQuery = "SELECT id FROM reviews WHERE deal_id = ? AND reviewer_id = ?";
    $checkStmt = $koneksi->prepare($checkQuery);
    $checkStmt->bind_param("ii", $deal_id, $reviewer_id);
    $checkStmt->execute();
    $checkResult = $checkStmt->get_result();
    $isExist = $checkResult->num_rows > 0;
    $checkStmt->close();

    if ($isExist) {
        // --- PERBAIKAN KEAMANAN 3: PREPARED STATEMENTS UNTUK UPDATE ---
        $query = "UPDATE reviews SET rating = ?, comment = ? WHERE deal_id = ? AND reviewer_id = ?";
        $stmt = $koneksi->prepare($query);
        // i = integer, s = string
        $stmt->bind_param("isii", $rating, $comment, $deal_id, $reviewer_id);
    } else {
        // --- PERBAIKAN KEAMANAN 4: PREPARED STATEMENTS UNTUK INSERT ---
        // reviewed_id = 2 tetap dipertahankan sesuai kode aslimu
        $query = "INSERT INTO reviews (deal_id, reviewer_id, reviewed_id, rating, comment) VALUES (?, ?, 2, ?, ?)";
        $stmt = $koneksi->prepare($query);
        $stmt->bind_param("iiis", $deal_id, $reviewer_id, $rating, $comment);
    }

    if ($stmt->execute()) {
        echo json_encode(["status" => "success", "message" => "Ulasan berhasil disimpan!"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal menyimpan ulasan: " . $stmt->error]);
    }
    $stmt->close();
    
} else {
    echo json_encode(["status" => "error", "message" => "Deal ID, User ID, dan Rating wajib diisi!"]);
}
?>