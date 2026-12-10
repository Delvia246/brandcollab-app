<?php
// --- PERBAIKAN CORS UNTUK FLUTTER WEB ---
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }
// ----------------------------------------

include 'koneksi.php'; 

$deal_id = isset($_GET['deal_id']) ? (int)$_GET['deal_id'] : 0;

// PERBAIKAN: Alias is_done jangan pakai isDone, biarkan is_done
$stmt = $koneksi->prepare("SELECT id, title, due_date as date, is_done FROM tasks WHERE deal_id = ? ORDER BY id ASC");
$stmt->bind_param("i", $deal_id);
$stmt->execute();
$result = $stmt->get_result();

$tasks = [];
while ($row = $result->fetch_assoc()) {
    // Konversi ke integer (1 atau 0) agar Flutter mudah membacanya
    $row['is_done'] = (int)$row['is_done']; 
    $tasks[] = $row;
}

echo json_encode(["status" => "success", "data" => $tasks]);
?>