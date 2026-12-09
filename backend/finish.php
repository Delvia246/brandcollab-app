<?php
header("Content-Type: text/html; charset=UTF-8");
include 'koneksi.php'; 

$order_id = isset($_GET['order_id']) ? $_GET['order_id'] : '';

if (!empty($order_id)) {
    // 1. UPDATE TABEL PAYMENTS JADI LUNAS
    $stmt1 = $koneksi->prepare("UPDATE payments SET status = 'Lunas' WHERE midtrans_order_id = ?");
    $stmt1->bind_param("s", $order_id);
    $stmt1->execute();
    
    // 2. CARI DEAL_ID UNTUK UPDATE TABEL DEALS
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
    
    echo "<h2>Pembayaran Berhasil! Database telah terupdate.</h2>";
} else {
    echo "<h2>Data Tidak Lengkap</h2>";
}
?>