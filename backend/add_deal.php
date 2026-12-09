<?php
// --- PERBAIKAN CORS ---
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS, PUT, DELETE");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->brand_name) && !empty($data->campaign_name)) {
    
    // --- PERBAIKAN KEAMANAN: TIDAK PERLU REAL_ESCAPE LAGI ---
    $brand_name = $data->brand_name;
    $campaign_name = $data->campaign_name;
    $platform = $data->platform ?? 'TikTok';
    $deadline = $data->deadline ?? '-';
    $payment_amount = $data->payment_amount ?? '0';
    
    // Kita pakai try-catch untuk nangkap error dari MySQL (Sesuai kodemu)
    try {
        // --- PERBAIKAN KEAMANAN: PREPARED STATEMENTS ---
        $query = "INSERT INTO deals (user_id, brand_name, campaign_name, platform, status, payment_status, payment_amount, progress_step, deadline, is_archived) 
                  VALUES (1, ?, ?, ?, 'Berjalan', 'Menunggu', ?, 0, ?, 0)";
        
        $stmt = $koneksi->prepare($query);
        
        if ($stmt) {
            // s = string (karena semuanya dikirim sebagai string/teks, termasuk nominal)
            $stmt->bind_param("sssss", $brand_name, $campaign_name, $platform, $payment_amount, $deadline);
            
            if ($stmt->execute()) {
                echo json_encode(["status" => "success", "message" => "Kerja sama berhasil ditambahkan"]);
            } else {
                echo json_encode(["status" => "error", "message" => "Gagal Execute: " . $stmt->error]);
            }
            $stmt->close();
        } else {
            echo json_encode(["status" => "error", "message" => "Prepare Error: " . $koneksi->error]);
        }
        
    } catch (mysqli_sql_exception $e) {
        // INI AKAN MENANGKAP ERROR ASLI DARI DATABASE
        echo json_encode(["status" => "error", "message" => "Database Error: " . $e->getMessage()]);
    }

} else {
    echo json_encode(["status" => "error", "message" => "Nama Brand dan Campaign wajib diisi!"]);
}
?>