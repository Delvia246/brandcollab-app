<?php
header('Content-Type: application/json');
include 'koneksi.php';

$json = file_get_contents('php://input');
$data = json_decode($json, true);

if ($data) {
    $order_id = $data['order_id'];
    $transaction_status = $data['transaction_status'];
    $fraud_status = $data['fraud_status'];

    // Midtrans mengirim status 'settlement' atau 'capture' jika pembayaran sukses
    if ($transaction_status == 'capture' || $transaction_status == 'settlement') {
        if ($fraud_status == 'accept') {
            // UPDATE DATABASE JADI LUNAS
            $query = "UPDATE deals SET payment_status = 'Lunas' WHERE midtrans_order_id = '$order_id'";
            mysqli_query($koneksi, $query);
        }
    } else if ($transaction_status == 'cancel' || $transaction_status == 'deny' || $transaction_status == 'expire') {
        // Pembayaran gagal/batal
        $query = "UPDATE deals SET payment_status = 'Gagal' WHERE midtrans_order_id = '$order_id'";
        mysqli_query($koneksi, $query);
    }

    echo json_encode(['status' => 'OK']);
} else {
    http_response_code(400);
    echo json_encode(['status' => 'Bad Request']);
}
?>