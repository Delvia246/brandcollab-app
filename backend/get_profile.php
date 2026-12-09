<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$user_id = isset($_GET['user_id']) ? $_GET['user_id'] : 0;

if ($user_id == 0) {
    echo json_encode(["status" => "error", "message" => "User ID tidak ditemukan"]);
    exit;
}

// 1. Ambil Data User
$userQuery = "SELECT nama_lengkap, email, role FROM users WHERE id = '$user_id'";
$userResult = mysqli_query($koneksi, $userQuery);
$userData = mysqli_fetch_assoc($userResult);

// 2. Hitung Total Deal Selesai
$dealQuery = "SELECT COUNT(*) as total_selesai FROM deals WHERE user_id = '$user_id' AND status = 'Selesai'";
$dealResult = mysqli_query($koneksi, $dealQuery);
$dealData = mysqli_fetch_assoc($dealResult);

// 3. Hitung Rata-rata Rating & Total Ulasan (Hanya mengambil ulasan YANG DITERIMA)
$reviewStatsQuery = "SELECT AVG(rating) as rata_rata, COUNT(*) as total_ulasan FROM reviews WHERE reviewed_id = '$user_id'";
$reviewStatsResult = mysqli_query($koneksi, $reviewStatsQuery);
$reviewStatsData = mysqli_fetch_assoc($reviewStatsResult);

// Format rata-rata (Jika kosong, jadikan 0)
$rata_rata = $reviewStatsData['rata_rata'] ? number_format((float)$reviewStatsData['rata_rata'], 1, '.', '') : '0.0';
$total_ulasan = $reviewStatsData['total_ulasan'] ?? 0;

// 4. Ambil Daftar Ulasan (JOIN dengan tabel users untuk dapat nama pemberi ulasan)
$listReviewQuery = "SELECT r.rating, r.comment, r.created_at, u.nama_lengkap as reviewer_name 
                    FROM reviews r 
                    JOIN users u ON r.reviewer_id = u.id 
                    WHERE r.reviewed_id = '$user_id' 
                    ORDER BY r.created_at DESC LIMIT 5";
$listReviewResult = mysqli_query($koneksi, $listReviewQuery);
$reviewsList = [];
while ($row = mysqli_fetch_assoc($listReviewResult)) {
    $reviewsList[] = $row;
}

// Gabungkan semua data ke dalam JSON
echo json_encode([
    "status" => "success",
    "data" => [
        "nama" => $userData['nama_lengkap'] ?? 'User',
        "email" => $userData['email'] ?? '-',
        "role" => $userData['role'] ?? 'Kreator',
        "total_selesai" => $dealData['total_selesai'] ?? 0,
        "rating" => $rata_rata,
        "total_ulasan" => $total_ulasan,
        "reviews" => $reviewsList
    ]
]);
?>