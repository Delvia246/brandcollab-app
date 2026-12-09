<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));
if (!empty($data->order_id)) {
    $order_id = $data->order_id;
    
    // 1. Update tabel payments
    $stmt1 = $koneksi->prepare("UPDATE payments SET status = 'Lunas' WHERE midtrans_order_id = ?");
    $stmt1->bind_param("s", $order_id);
    $stmt1->execute();
    
    // 2. Cari deal_id untuk update tabel deals
    $stmt2 = $koneksi->prepare("SELECT deal_id FROM payments WHERE midtrans_order_id = ?");
    $stmt2->bind_param("s", $order_id);
    $stmt2->execute();
    $res = $stmt2->get_result()->fetch_assoc();
    
    if ($res) {
        $deal_id = $res['deal_id'];
        $stmt3 = $koneksi->prepare("UPDATE deals SET payment_status = 'Lunas' WHERE id = ?");
        $stmt3->bind_param("i", $deal_id);
        $stmt3->execute();
    }
    echo json_encode(["status" => "success"]);
} else {
    echo json_encode(["status" => "error"]);
}
?>