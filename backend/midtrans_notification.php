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
        
        // --- LOGIKA BARU: Update tabel payments (Jika ada) ---
        $queryPay = "UPDATE payments SET status = 'Lunas' WHERE midtrans_order_id = '$order_id'";
        @mysqli_query($koneksi, $queryPay); // Tanda @ agar tidak error jika tabel belum siap

        // --- LOGIKA BARU: Cek apakah ini DP atau Lunas Penuh ---
        $getDealId = @mysqli_query($koneksi, "SELECT deal_id FROM payments WHERE midtrans_order_id = '$order_id'");
        
        if ($getDealId && mysqli_num_rows($getDealId) > 0) {
            $rowDeal = mysqli_fetch_assoc($getDealId);
            $deal_id = $rowDeal['deal_id'];

            // Ambil total tagihan asli dari deals
            $getTagihan = mysqli_query($koneksi, "SELECT payment_amount FROM deals WHERE id = '$deal_id'");
            $rowTagihan = mysqli_fetch_assoc($getTagihan);
            $total_tagihan = (float)$rowTagihan['payment_amount'];

            // Hitung total uang yang sudah masuk (Lunas)
            $getTotalBayar = mysqli_query($koneksi, "SELECT SUM(amount) as total FROM payments WHERE deal_id = '$deal_id' AND status = 'Lunas'");
            $rowBayar = mysqli_fetch_assoc($getTotalBayar);
            $total_sudah_dibayar = (float)$rowBayar['total'];

            // Tentukan status di tabel deals
            if ($total_sudah_dibayar >= $total_tagihan) {
                $status_akhir = 'Lunas';
            } else if ($total_sudah_dibayar > 0) {
                $status_akhir = 'DP Lunas'; 
            } else {
                $status_akhir = 'Menunggu';
            }

            $queryUpdateDeals = "UPDATE deals SET payment_status = '$status_akhir' WHERE id = '$deal_id'";
            mysqli_query($koneksi, $queryUpdateDeals);
            
        } else {
            // FALLBACK AMAN: Jika tabel payments bermasalah/kosong, gunakan kodemu yang lama
            $query = "UPDATE deals SET payment_status = 'Lunas' WHERE midtrans_order_id = '$order_id'";
            mysqli_query($koneksi, $query);
        }
        // -----------------------------------------------------

        file_put_contents($log_file, date('Y-m-d H:i:s') . " | SUKSES UPDATE DB untuk Order ID: " . $order_id . "\n", FILE_APPEND);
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