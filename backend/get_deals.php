<?php
// --- HEADER CORS ---
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS, PUT, DELETE");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
header("Content-Type: application/json; charset=UTF-8");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$user_id = isset($_GET['user_id']) ? $_GET['user_id'] : 1;

$query = "SELECT * FROM deals WHERE user_id = '$user_id' ORDER BY id DESC";
$result = mysqli_query($koneksi, $query);

// --- TAMBAHAN X-RAY UNTUK CEK ERROR DATABASE ---
if (!$result) {
    echo json_encode([
        "status" => "error", 
        "message" => "Query Error: " . mysqli_error($koneksi)
    ]);
    exit;
}
// ------------------------------------------------

$deals = [];
while ($row = mysqli_fetch_assoc($result)) {
    $deals[] = $row;
}

// Jika data kosong, Flutter akan menampilkan 'Tidak ada data pembayaran'
echo json_encode(["status" => "success", "data" => $deals]);
?>