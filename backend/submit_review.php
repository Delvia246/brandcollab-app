<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(200); exit(); }

include 'koneksi.php'; 

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->deal_id) && !empty($data->reviewer_id) && !empty($data->rating)) {
    $deal_id = mysqli_real_escape_string($koneksi, $data->deal_id);
    $reviewer_id = mysqli_real_escape_string($koneksi, $data->reviewer_id);
    $rating = mysqli_real_escape_string($koneksi, $data->rating);
    $comment = mysqli_real_escape_string($koneksi, $data->comment ?? '');

    $checkQuery = "SELECT id FROM reviews WHERE deal_id = '$deal_id' AND reviewer_id = '$reviewer_id'";
    $checkResult = mysqli_query($koneksi, $checkQuery);

    if (mysqli_num_rows($checkResult) > 0) {
        $query = "UPDATE reviews SET rating = '$rating', comment = '$comment' WHERE deal_id = '$deal_id' AND reviewer_id = '$reviewer_id'";
    } else {
        // reviewed_id = 2 untuk sementara (karena kita belum punya sistem role yang memisahkan siapa mereview siapa secara dinamis)
        $query = "INSERT INTO reviews (deal_id, reviewer_id, reviewed_id, rating, comment) VALUES ('$deal_id', '$reviewer_id', 2, '$rating', '$comment')";
    }

    if (mysqli_query($koneksi, $query)) {
        echo json_encode(["status" => "success", "message" => "Ulasan berhasil disimpan!"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal menyimpan ulasan: " . mysqli_error($koneksi)]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Deal ID, User ID, dan Rating wajib diisi!"]);
}
?>