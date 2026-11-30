<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

// Include your database connection file
include 'koneksi.php';

// Get the filter value from the request URL.
// Example: get_deals.php?status=Berjalan
$filterStatus = isset($_GET['status']) ? $_GET['status'] : 'Semua';

// Start with a base SQL query
$sql = "SELECT * FROM deals";
$params = [];
$types = "";

// If a specific filter is chosen (not 'Semua'), add a WHERE clause
if ($filterStatus != 'Semua') {
    // Using parameterized queries is crucial for security to prevent SQL injection[reference:1]
    $sql .= " WHERE status = ?";
    $params[] = $filterStatus;
    $types .= "s"; // 's' means string
}

// Example for handling the 'Bola di aku' filter (if you have a user_id)
// if ($filterStatus == 'Bola di aku') {
//     $sql .= " WHERE user_id = ?";
//     $params[] = 1; // Assuming current user ID is 1
// }

$stmt = $koneksi->prepare($sql);

// Bind parameters if there are any
if (!empty($params)) {
    $stmt->bind_param($types, ...$params);
}

$stmt->execute();
$result = $stmt->get_result();

$deals = [];
while ($row = $result->fetch_assoc()) {
    $deals[] = $row;
}

// Return the data as JSON
echo json_encode(["status" => "success", "data" => $deals]);

$stmt->close();
$koneksi->close();
?>