<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

require_once 'vendor/autoload.php'; // Pastikan sudah install composer google/apiclient
include 'koneksi.php';

// --- PERBAIKAN: CLIENT ID SUDAH DISESUAIKAN DENGAN FLUTTER ---
$client_id = '1052121368905-u2j53iees15mg1bvmtbbif8go2gdnq78.apps.googleusercontent.com'; 

$data = json_decode(file_get_contents("php://input"));
$id_token = $data->id_token ?? '';

if (empty($id_token)) {
    echo json_encode(["status" => "error", "message" => "Token tidak ditemukan"]);
    exit;
}

$client = new Google_Client(['client_id' => $client_id]);

try {
    $payload = $client->verifyIdToken($id_token);
    
    if ($payload) {
        $google_id = $payload['sub']; 
        $email = $payload['email'];
        $nama = $payload['name'] ?? 'Pengguna Google';
        
        // Cek apakah email sudah terdaftar
        $query = "SELECT id, nama_lengkap, username FROM users WHERE email = '$email'";
        $result = mysqli_query($koneksi, $query);
        
        if (mysqli_num_rows($result) > 0) {
            // Jika email sudah ada, Login!
            $user = mysqli_fetch_assoc($result);
            // Update google_id kalau sebelumnya belum ada
            mysqli_query($koneksi, "UPDATE users SET google_id = '$google_id' WHERE id = '{$user['id']}'");
            
            echo json_encode([
                "status" => "success", 
                "user_id" => $user['id'],
                "nama" => $user['nama_lengkap'],
                "username" => $user['username']
            ]);
        } else {
            // Jika email belum ada, Daftarkan otomatis
            $username_otomatis = explode('@', $email)[0]; 
            $query_insert = "INSERT INTO users (google_id, email, username, nama_lengkap, password) 
                             VALUES ('$google_id', '$email', '$username_otomatis', '$nama', '')"; // Password kosong karena pakai Google
            
            if (mysqli_query($koneksi, $query_insert)) {
                $new_id = mysqli_insert_id($koneksi);
                echo json_encode([
                    "status" => "success", 
                    "user_id" => $new_id,
                    "nama" => $nama,
                    "username" => $username_otomatis
                ]);
            } else {
                echo json_encode(["status" => "error", "message" => "Gagal mendaftarkan user"]);
            }
        }
    } else {
        echo json_encode(["status" => "error", "message" => "Token tidak valid"]);
    }
} catch (Exception $e) {
    echo json_encode(["status" => "error", "message" => "Error: " . $e->getMessage()]);
}
?>