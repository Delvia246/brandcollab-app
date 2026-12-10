<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$deal_id = isset($_GET['deal_id']) ? (int)$_GET['deal_id'] : 0;

$stmt = $koneksi->prepare("SELECT * FROM payments WHERE deal_id = ? ORDER BY created_at DESC");
$stmt->bind_param("i", $deal_id);
$stmt->execute();
$result = $stmt->get_result();

$payments = [];
while ($row = $result->fetch_assoc()) {
    $payments[] = $row;
}

echo json_encode(["status" => "success", "data" => $payments]);
?>