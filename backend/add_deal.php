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
    
    $brand_name = mysqli_real_escape_string($koneksi, $data->brand_name);
    $campaign_name = mysqli_real_escape_string($koneksi, $data->campaign_name);
    $platform = mysqli_real_escape_string($koneksi, $data->platform ?? 'TikTok');
    $deadline = mysqli_real_escape_string($koneksi, $data->deadline ?? '-');
    $payment_amount = mysqli_real_escape_string($koneksi, $data->payment_amount ?? '0');
    
    // Kita pakai try-catch untuk nangkap error dari MySQL
    try {
        $query = "INSERT INTO deals (user_id, brand_name, campaign_name, platform, status, payment_status, payment_amount, progress_step, deadline, is_archived) 
                  VALUES ('1', '$brand_name', '$campaign_name', '$platform', 'Berjalan', 'Menunggu', '$payment_amount', 0, '$deadline', 0)";
        
        if (mysqli_query($koneksi, $query)) {
            echo json_encode(["status" => "success", "message" => "Kerja sama berhasil ditambahkan"]);
        } else {
            echo json_encode(["status" => "error", "message" => "Gagal Query: " . mysqli_error($koneksi)]);
        }
    } catch (mysqli_sql_exception $e) {
        // INI AKAN MENANGKAP ERROR ASLI DARI DATABASE
        echo json_encode(["status" => "error", "message" => "Database Error: " . $e->getMessage()]);
    }

} else {
    echo json_encode(["status" => "error", "message" => "Nama Brand dan Campaign wajib diisi!"]);
}
?>