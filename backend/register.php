<?php
// --- PERBAIKAN HEADER CORS ---
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit(0);
}

$host = "localhost";
$user = "root"; 
$pass = ""; 
$db   = "brandcollab_db";

$koneksi = new mysqli($host, $user, $pass, $db);

if ($koneksi->connect_error) {
    die(json_encode(["status" => "error", "message" => "Koneksi database gagal"]));
}

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->nama_lengkap) && !empty($data->email) && !empty($data->password)) {
    $nama = $data->nama_lengkap;
    $username = strtolower(str_replace(' ', '', $nama)); 
    $email = $data->email;
    $password = $data->password; 

    $cek_email = $koneksi->query("SELECT * FROM users WHERE email = '$email'");
    if ($cek_email->num_rows > 0) {
        echo json_encode(["status" => "error", "message" => "Email sudah terdaftar!"]);
        exit;
    }

    // --- TAMBAHAN KEAMANAN: HASH PASSWORD ---
    $hashed_password = password_hash($password, PASSWORD_DEFAULT);

    $query = "INSERT INTO users (nama_lengkap, username, email, password, role) VALUES ('$nama', '$username', '$email', '$hashed_password', 'Kreator')";
    
    if ($koneksi->query($query)) {
        echo json_encode(["status" => "success", "message" => "Registrasi berhasil"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal mendaftar"]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Data tidak lengkap"]);
}
?>