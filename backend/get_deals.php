<?php
// --- HEADER CORS ---
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS, PUT, DELETE");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
header("Content-Type: application/json; charset=UTF-8");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

// Memastikan user_id berupa angka (integer)
$user_id = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 1;

// --- PERBAIKAN KEAMANAN: PREPARED STATEMENTS ---
$stmt = $koneksi->prepare("SELECT * FROM deals WHERE user_id = ? ORDER BY id DESC");

// --- X-RAY UNTUK CEK ERROR DATABASE ---
if (!$stmt) {
    echo json_encode([
        "status" => "error", 
        "message" => "Prepare Error: " . $koneksi->error
    ]);
    exit;
}

// Ikat parameter (i = integer, s = string)
$stmt->bind_param("i", $user_id);

if (!$stmt->execute()) {
    echo json_encode([
        "status" => "error", 
        "message" => "Execute Error: " . $stmt->error
    ]);
    exit;
}

$result = $stmt->get_result();
$deals = [];

while ($row = $result->fetch_assoc()) {
    $deals[] = $row;
}

$stmt->close();

// Jika data kosong, Flutter akan menampilkan 'Tidak ada data pembayaran'
echo json_encode(["status" => "success", "data" => $deals]);
?>