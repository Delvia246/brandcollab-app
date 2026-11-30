<?php
// --- HEADER CORS ---
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

// 1. Server Key Midtrans Sandbox kamu
$server_key = 'SB-Mid-server-8PTatc_BN1un876TZt28NjzU'; 

// 2. Tangkap data dari Flutter
$data = json_decode(file_get_contents("php://input"));

if (!empty($data->order_id) && !empty($data->gross_amount)) {
    
    $order_id = $data->order_id;
    // Pastikan gross_amount berupa angka bulat (integer)
    $gross_amount = (int)$data->gross_amount; 

    // 3. Siapkan data transaksi untuk Midtrans
    $transaction_data = array(
        'transaction_details' => array(
            'order_id' => $order_id,
            'gross_amount' => $gross_amount,
        ),
    );

    // 4. Proses Tembak API Midtrans via cURL
    $curl = curl_init();
    curl_setopt_array($curl, array(
        CURLOPT_URL => "https://app.sandbox.midtrans.com/snap/v1/transactions",
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_ENCODING => "",
        CURLOPT_MAXREDIRS => 10,
        CURLOPT_TIMEOUT => 30,
        CURLOPT_HTTP_VERSION => CURL_HTTP_VERSION_1_1,
        CURLOPT_CUSTOMREQUEST => "POST",
        CURLOPT_POSTFIELDS => json_encode($transaction_data),
        CURLOPT_HTTPHEADER => array(
            "accept: application/json",
            "content-type: application/json",
            "authorization: Basic " . base64_encode($server_key . ":"),
        ),
    ));

    $response = curl_exec($curl);
    $err = curl_error($curl);
    curl_close($curl);

    if ($err) {
        echo json_encode(["status" => "error", "message" => "cURL Error: " . $err]);
    } else {
        // Kembalikan respons asli dari Midtrans ke Flutter (berisi token & redirect_url)
        echo $response;
    }
} else {
    echo json_encode(["status" => "error", "message" => "Order ID dan Nominal wajib diisi!"]);
}
?>