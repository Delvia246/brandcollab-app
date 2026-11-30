<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");
include 'koneksi.php';

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->id) && !empty($data->action)) {
    $id = $data->id;
    
    if ($data->action == 'hapus') {
        $query = "DELETE FROM deals WHERE id = '$id'";
    } else if ($data->action == 'arsip') {
        $query = "UPDATE deals SET is_archived = 1 WHERE id = '$id'";
    }

    if (mysqli_query($koneksi, $query)) {
        echo json_encode(["status" => "success", "message" => "Aksi berhasil"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal memproses aksi"]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Data tidak lengkap"]);
}
?>