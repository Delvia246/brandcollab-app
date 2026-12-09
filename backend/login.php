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

if (!empty($data->email) && !empty($data->password)) {
    $email = $data->email;
    $password = $data->password;

    $stmt = $koneksi->prepare("SELECT * FROM users WHERE email = ?");
    $stmt->bind_param("s", $email);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($result->num_rows > 0) {
        $row = $result->fetch_assoc();
        $db_password = $row['password'];

        // --- PERBAIKAN KEAMANAN: MENGGUNAKAN PASSWORD_VERIFY ---
        $is_login_valid = false;

        if (password_verify($password, $db_password)) {
            // Login berhasil (Password sudah dalam bentuk hash aman)
            $is_login_valid = true;
        } 
        else if ($password === $db_password) {
            // FALLBACK: Jika user lama login pakai teks biasa, kita izinkan sekali ini
            $is_login_valid = true;
            
            // Lalu otomatis upgrade password ke bentuk hash di database
            $new_hash = password_hash($password, PASSWORD_DEFAULT);
            $update_stmt = $koneksi->prepare("UPDATE users SET password = ? WHERE id = ?");
            $update_stmt->bind_param("si", $new_hash, $row['id']);
            $update_stmt->execute();
            $update_stmt->close();
        }

        if ($is_login_valid) {
            echo json_encode([
                "status" => "success",
                "message" => "Login berhasil",
                "user" => [
                    "id" => $row['id'], 
                    "nama" => $row['nama_lengkap'],
                    "username" => $row['username'],
                    "email" => $row['email'], 
                    "role" => $row['role'] ?? 'Kreator' 
                ]
            ]);
        } else {
            echo json_encode(["status" => "error", "message" => "Password salah"]);
        }
    } else {
        echo json_encode(["status" => "error", "message" => "Email tidak terdaftar"]);
    }
    $stmt->close();
} else {
    echo json_encode(["status" => "error", "message" => "Data tidak lengkap"]);
}
$koneksi->close();
?>