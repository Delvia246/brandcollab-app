<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'koneksi.php'; 

$deal_id = isset($_GET['deal_id']) ? (int)$_GET['deal_id'] : 0;

$stmt = $koneksi->prepare("SELECT id, title, due_date as date, is_done as isDone FROM tasks WHERE deal_id = ? ORDER BY id ASC");
$stmt->bind_param("i", $deal_id);
$stmt->execute();
$result = $stmt->get_result();

$tasks = [];
while ($row = $result->fetch_assoc()) {
    // Konversi isDone ke boolean (true/false)
    $row['isDone'] = (bool)$row['isDone']; 
    $tasks[] = $row;
}

echo json_encode(["status" => "success", "data" => $tasks]);
?>