<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->deal_id) && !empty($data->amount)) {
    $deal_id = (int)$data->deal_id;
    $amount = (float)$data->amount;
    
    // Generate dummy Order ID (karena belum pakai Midtrans asli)
    $midtrans_order_id = "ORDER-" . time() . rand(1000, 9999);
    $status = "Lunas";

    $stmt = $koneksi->prepare("INSERT INTO payments (deal_id, midtrans_order_id, amount, status) VALUES (?, ?, ?, ?)");
    $stmt->bind_param("isds", $deal_id, $midtrans_order_id, $amount, $status);
    
    if ($stmt->execute()) {
        // Catat ke Aktivitas (Opsional)
        $act_title = "Pembayaran Diterima";
        $act_desc = "Pembayaran sebesar Rp " . number_format($amount, 0, ',', '.') . " telah dicatat.";
        $act_type = "payment";
        $stmt_act = $koneksi->prepare("INSERT INTO activities (deal_id, title, description, icon_type) VALUES (?, ?, ?, ?)");
        $stmt_act->bind_param("isss", $deal_id, $act_title, $act_desc, $act_type);
        $stmt_act->execute();
        $stmt_act->close();

        echo json_encode(["status" => "success", "message" => "Pembayaran berhasil dicatat"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal mencatat pembayaran: " . $stmt->error]);
    }
    $stmt->close();
} else {
    echo json_encode(["status" => "error", "message" => "Data tidak lengkap"]);
}
?>