<?php
// --- HEADER CORS ---
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$server_key = 'SB-Mid-server-8PTatc_BN1un876TZt28NjzU'; 
$data = json_decode(file_get_contents("php://input"));

if (!empty($data->order_id) && !empty($data->gross_amount) && !empty($data->deal_id)) {
    $order_id = $data->order_id;
    $gross_amount = (int)$data->gross_amount; 
    $deal_id = (int)$data->deal_id; 

    // --- SIMPAN KE TABEL PAYMENTS ---
    $queryPayment = "INSERT INTO payments (deal_id, midtrans_order_id, amount, status) VALUES (?, ?, ?, 'Pending')";
    $stmt1 = $koneksi->prepare($queryPayment);
    if ($stmt1) {
        $stmt1->bind_param("isi", $deal_id, $order_id, $gross_amount);
        $stmt1->execute();
        $stmt1->close();
    }

    // --- UPDATE TABEL DEALS ---
    $queryUpdate = "UPDATE deals SET midtrans_order_id = ? WHERE id = ?";
    $stmt2 = $koneksi->prepare($queryUpdate);
    if ($stmt2) {
        $stmt2->bind_param("si", $order_id, $deal_id);
        $stmt2->execute();
        $stmt2->close();
    }

    // --- PERBAIKAN FINAL: URL FINISH DUMMY (BUKAN URL FLUTTER) ---
    $transaction_data = array(
        'transaction_details' => array(
            'order_id' => $order_id,
            'gross_amount' => $gross_amount,
        ),
        'callbacks' => array(
            'finish' => 'http://localhost/brandcollab-app/backend/finish.php' // URL Jembatan
        )
    );

    // KODE CURL KE MIDTRANS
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

    if ($err) {
        echo json_encode(["status" => "error", "message" => "cURL Error: " . $err]);
    } else {
        echo $response;
    }
} else {
    echo json_encode(["status" => "error", "message" => "Order ID, Nominal, dan Deal ID wajib diisi!"]);
}
?>