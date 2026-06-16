<?php
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['status' => 'error', 'message' => 'Method not allowed']);
    exit;
}

$uploadDir = __DIR__ . '/uploads/';
if (!is_dir($uploadDir)) {
    mkdir($uploadDir, 0755, true);
}

if (!isset($_FILES['photo']) || $_FILES['photo']['error'] !== UPLOAD_ERR_OK) {
    http_response_code(400);
    echo json_encode(['status' => 'error', 'message' => 'No photo uploaded']);
    exit;
}

$file = $_FILES['photo'];
$maxSize = 5 * 1024 * 1024;
if ($file['size'] > $maxSize) {
    http_response_code(413);
    echo json_encode(['status' => 'error', 'message' => 'File too large (max 5MB)']);
    exit;
}

$ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
$allowedExts = ['jpg', 'jpeg', 'png', 'webp'];
if (!in_array($ext, $allowedExts)) {
    http_response_code(400);
    echo json_encode(['status' => 'error', 'message' => 'Invalid file type']);
    exit;
}

$filename = uniqid('pdam_') . '.webp';
$destPath = $uploadDir . $filename;

$image = null;
if ($ext === 'png') {
    $image = imagecreatefrompng($file['tmp_name']);
} else {
    $image = imagecreatefromjpeg($file['tmp_name']);
}

if (!$image) {
    http_response_code(500);
    echo json_encode(['status' => 'error', 'message' => 'Failed to process image']);
    exit;
}

$width = imagesx($image);
$height = imagesy($image);
$maxDim = 1200;
if ($width > $maxDim || $height > $maxDim) {
    $ratio = $width / $height;
    if ($width > $height) {
        $newWidth = $maxDim;
        $newHeight = $maxDim / $ratio;
    } else {
        $newHeight = $maxDim;
        $newWidth = $maxDim * $ratio;
    }
    $resized = imagecreatetruecolor($newWidth, $newHeight);
    imagecopyresampled($resized, $image, 0, 0, 0, 0, $newWidth, $newHeight, $width, $height);
    imagedestroy($image);
    $image = $resized;
}

imagewebp($image, $destPath, 75);
imagedestroy($image);

$protocol = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
$host = $_SERVER['HTTP_HOST'] ?? 'localhost';
$baseUrl = "$protocol://$host";
$baseDir = dirname($_SERVER['SCRIPT_NAME']);
$photoUrl = $baseUrl . $baseDir . '/uploads/' . $filename;

echo json_encode([
    'status' => 'ok',
    'url' => $photoUrl,
]);
