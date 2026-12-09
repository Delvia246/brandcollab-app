<?php
// --- HEADER CORS ---
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
header("Content-Type: application/json; charset=UTF-8");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->id) && !empty($data->nama_lengkap)) {
    // --- PERBAIKAN KEAMANAN 1: TYPE CASTING ---
    // Memastikan ID benar-benar angka murni
    $id = (int) $data->id;
    
    // --- PERBAIKAN KEAMANAN 2: HAPUS REAL_ESCAPE (Tidak perlu karena pakai Prepared) ---
    $nama = $data->nama_lengkap;
    $username = $data->username;
    $bio = $data->bio ?? ''; 

    // --- PERBAIKAN KEAMANAN 3: PREPARED STATEMENTS ---
    // Query update data user menggunakan parameter (?)
    $query = "UPDATE users SET nama_lengkap = ?, username = ?, niche = ? WHERE id = ?";
    $stmt = $koneksi->prepare($query);
    
    if ($stmt) {
        // "s" = string (nama, username, bio), "i" = integer (id)
        $stmt->bind_param("sssi", $nama, $username, $bio, $id);
        
        if ($stmt->execute()) {
            echo json_encode(["status" => "success", "message" => "Profil berhasil diperbarui"]);
        } else {
            echo json_encode(["status" => "error", "message" => "Gagal update database: " . $stmt->error]);
        }
        $stmt->close();
    } else {
        echo json_encode(["status" => "error", "message" => "Prepare Error: " . $koneksi->error]);
    }
    
} else {
    echo json_encode(["status" => "error", "message" => "Data tidak lengkap"]);
}
?>