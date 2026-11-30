<?php
// --- HEADER CORS ---
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS, PUT, DELETE");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
header("Content-Type: application/json; charset=UTF-8");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

// TANGKAP user_id DARI FLUTTER (Jika tidak ada, default ke 1)
$user_id = isset($_GET['user_id']) ? $_GET['user_id'] : 1;

$query = "SELECT * FROM deals WHERE user_id = '$user_id' ORDER BY id DESC";
$result = mysqli_query($koneksi, $query);
$deals = [];

while ($row = mysqli_fetch_assoc($result)) {
    $deals[] = $row;
}

echo json_encode(["status" => "success", "data" => $deals]);
?>