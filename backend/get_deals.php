<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'koneksi.php'; // Pastikan file koneksi.php kamu sudah benar

$query = "SELECT * FROM deals WHERE user_id = 1 ORDER BY id DESC";
$result = mysqli_query($koneksi, $query);
$deals = [];

while ($row = mysqli_fetch_assoc($result)) {
    $deals[] = $row;
}

echo json_encode(["status" => "success", "data" => $deals]);
?>