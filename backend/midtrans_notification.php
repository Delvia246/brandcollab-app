<?php
// 1. Matikan tampilan error agar tidak mengembalikan respon 500 ke Midtrans
ini_set('display_errors', 0);
error_reporting(E_ALL);

// 2. Panggil koneksi database
include 'koneksi.php'; 

// 3. Ambil data mentah dari Midtrans (formatnya JSON)
$json = file_get_contents('php://input');
$data = json_decode($json, true);

// 4. Catat aktivitas ke file log (untuk debugging)
$log_file = 'midtrans_log.txt';
file_put_contents($log_file, date('Y-m-d H:i:s') . " | DATA MASUK: " . $json . "\n", FILE_APPEND);

// 5. Cek apakah data order_id dan status ada
if (isset($data['order_id']) && isset($data['transaction_status'])) {
    $order_id = $data['order_id'];
    $transaction_status = $data['transaction_status'];

    // Jika statusnya settlement (pembayaran sukses)
    if ($transaction_status == 'settlement' || $transaction_status == 'capture') {
        
        // Update database: Cari yang midtrans_order_id-nya cocok, lalu ubah jadi Lunas
        $query = "UPDATE deals SET payment_status = 'Lunas' WHERE midtrans_order_id = '$order_id'";
        
        if (mysqli_query($koneksi, $query)) {
            file_put_contents($log_file, date('Y-m-d H:i:s') . " | SUKSES UPDATE DB untuk Order ID: " . $order_id . "\n", FILE_APPEND);
        } else {
            file_put_contents($log_file, date('Y-m-d H:i:s') . " | GAGAL UPDATE DB: " . mysqli_error($koneksi) . "\n", FILE_APPEND);
        }
    } else {
        file_put_contents($log_file, date('Y-m-d H:i:s') . " | STATUS BUKAN SETTLEMENT: " . $transaction_status . "\n", FILE_APPEND);
    }

    // Berikan respon 200 OK ke Midtrans
    http_response_code(200);
    echo "OK";
} else {
    // Jika data kosong
    http_response_code(400);
    echo "Data tidak lengkap";
}
?>