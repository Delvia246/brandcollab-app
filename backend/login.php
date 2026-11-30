<?php
// --- PERBAIKAN HEADER CORS ---
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

// Jika Chrome mengirim request OPTIONS (pengetukan pintu), langsung izinkan
if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit(0);
}
// -----------------------------

$host = "localhost";
$user = "root"; 
$pass = ""; 
$db   = "brandcollab_db";

$koneksi = new mysqli($host, $user, $pass, $db);

if ($koneksi->connect_error) {
    die(json_encode(["status" => "error", "message" => "Koneksi database gagal"]));
}

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->email) && !empty($data->password)) {
    $email = $data->email;
    $password = $data->password;

    $query = "SELECT * FROM users WHERE email = '$email'";
    $result = $koneksi->query($query);

    if ($result->num_rows > 0) {
        $row = $result->fetch_assoc();
        if ($password == $row['password']) {
            echo json_encode([
                "status" => "success",
                "message" => "Login berhasil",
                "user" => [
                    "id" => $row['id'], 
                    "nama" => $row['nama_lengkap'],
                    "username" => $row['username'] // TAMBAHAN: Agar username terbaca di Flutter
                ]
            ]);
        } else {
            echo json_encode(["status" => "error", "message" => "Password salah"]);
        }
    } else {
        echo json_encode(["status" => "error", "message" => "Email tidak terdaftar"]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Data tidak lengkap"]);
}
?>