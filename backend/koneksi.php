<?php
// ==========================================
// FILE KONEKSI DATABASE (FINAL FIX)
// ==========================================

// Konfigurasi Database XAMPP Macbook
$host = "localhost";
$user = "root";
$pass = ""; // Di Macbook XAMPP, password default biasanya kosong
$db   = "brandcollab_db"; // Nama database sesuai di phpMyAdmin kamu

// Membuat koneksi ke MySQL
$koneksi = mysqli_connect($host, $user, $pass, $db);

// Cek apakah koneksi berhasil atau gagal
if (!$koneksi) {
    // Jika gagal (misal XAMPP mati atau nama database salah), 
    // kita kirim pesan error dalam format JSON agar Flutter bisa membacanya
    header('Content-Type: application/json');
    http_response_code(500); 
    echo json_encode([
        "status" => "error", 
        "message" => "Koneksi ke database gagal: " . mysqli_connect_error()
    ]);
    exit(); // Hentikan program agar tidak lanjut ke bawah
}

// Mengatur karakter agar mendukung teks internasional/emoji
mysqli_set_charset($koneksi, "utf8mb4");

// Catatan: JANGAN menambahkan echo apapun di sini jika koneksi sukses,
// agar tidak merusak format JSON di file PHP lainnya (seperti login.php atau add_deal.php).
?>