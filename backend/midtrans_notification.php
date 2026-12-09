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
        
        // --- PERBAIKAN KEAMANAN 1: UPDATE PAYMENTS (PREPARED) ---
        $queryPay = "UPDATE payments SET status = 'Lunas' WHERE midtrans_order_id = ?";
        $stmtPay = $koneksi->prepare($queryPay);
        if ($stmtPay) {
            $stmtPay->bind_param("s", $order_id);
            $stmtPay->execute();
            $stmtPay->close();
        }

        // --- PERBAIKAN KEAMANAN 2: SELECT DEAL_ID (PREPARED) ---
        $queryDealId = "SELECT deal_id FROM payments WHERE midtrans_order_id = ?";
        $stmtDealId = $koneksi->prepare($queryDealId);
        $stmtDealId->bind_param("s", $order_id);
        $stmtDealId->execute();
        $getDealId = $stmtDealId->get_result();
        
        if ($getDealId && $getDealId->num_rows > 0) {
            $rowDeal = $getDealId->fetch_assoc();
            $deal_id = (int)$rowDeal['deal_id'];
            $stmtDealId->close();

            // --- PERBAIKAN KEAMANAN 3: SELECT TAGIHAN (PREPARED) ---
            $queryTagihan = "SELECT payment_amount FROM deals WHERE id = ?";
            $stmtTagihan = $koneksi->prepare($queryTagihan);
            $stmtTagihan->bind_param("i", $deal_id);
            $stmtTagihan->execute();
            $getTagihan = $stmtTagihan->get_result();
            $rowTagihan = $getTagihan->fetch_assoc();
            $total_tagihan = (float)$rowTagihan['payment_amount'];
            $stmtTagihan->close();

            // --- PERBAIKAN KEAMANAN 4: HITUNG TOTAL BAYAR (PREPARED) ---
            $queryTotalBayar = "SELECT SUM(amount) as total FROM payments WHERE deal_id = ? AND status = 'Lunas'";
            $stmtTotalBayar = $koneksi->prepare($queryTotalBayar);
            $stmtTotalBayar->bind_param("i", $deal_id);
            $stmtTotalBayar->execute();
            $getTotalBayar = $stmtTotalBayar->get_result();
            $rowBayar = $getTotalBayar->fetch_assoc();
            $total_sudah_dibayar = (float)$rowBayar['total'];
            $stmtTotalBayar->close();

            // Tentukan status di tabel deals
            if ($total_sudah_dibayar >= $total_tagihan) {
                $status_akhir = 'Lunas';
            } else if ($total_sudah_dibayar > 0) {
                $status_akhir = 'DP Lunas'; 
            } else {
                $status_akhir = 'Menunggu';
            }

            // --- PERBAIKAN KEAMANAN 5: UPDATE DEALS STATUS (PREPARED) ---
            $queryUpdateDeals = "UPDATE deals SET payment_status = ? WHERE id = ?";
            $stmtUpdateDeals = $koneksi->prepare($queryUpdateDeals);
            if ($stmtUpdateDeals) {
                $stmtUpdateDeals->bind_param("si", $status_akhir, $deal_id);
                $stmtUpdateDeals->execute();
                $stmtUpdateDeals->close();
            }
            
        } else {
            if ($stmtDealId) $stmtDealId->close();
            
            // FALLBACK AMAN: Jika tabel payments kosong, gunakan kodemu yang lama
            $queryFallback = "UPDATE deals SET payment_status = 'Lunas' WHERE midtrans_order_id = ?";
            $stmtFallback = $koneksi->prepare($queryFallback);
            if ($stmtFallback) {
                $stmtFallback->bind_param("s", $order_id);
                $stmtFallback->execute();
                $stmtFallback->close();
            }
        }

        file_put_contents($log_file, date('Y-m-d H:i:s') . " | SUKSES UPDATE DB untuk Order ID: " . $order_id . "\n", FILE_APPEND);
    } else {
        file_put_contents($log_file, date('Y-m-d H:i:s') . " | STATUS BUKAN SETTLEMENT: " . $transaction_status . "\n", FILE_APPEND);
    }

    // Berikan respon 200 OK ke Midtrans (TETAP UTUH)
    http_response_code(200);
    echo "OK";
} else {
    // Jika data kosong
    http_response_code(400);
    echo "Data tidak lengkap";
}
?>