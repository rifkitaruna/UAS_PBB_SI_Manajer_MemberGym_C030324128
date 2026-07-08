<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Content-Type');

$pdo = new PDO('mysql:host=127.0.0.1;dbname=si_pelanggan', 'root', '');
$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

$data = json_decode(file_get_contents('php://input'), true) ?? [];
$action = $data['action'] ?? '';

if ($action === 'list' || $action === '') {
    $stmt = $pdo->query('SELECT * FROM anggota ORDER BY id_anggota DESC');
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
    echo json_encode(array_map(function ($row) {
        return [
            'id' => $row['id_anggota'],
            'username' => $row['username'],
            'name' => $row['nama'],
            'address' => $row['alamat'],
            'email' => $row['email'],
            'phone' => $row['no_hp'],
            'password' => $row['password'],
            'role' => $row['role'],
            'tanggalDaftar' => $row['tanggal_daftar'],
        ];
    }, $rows));
    exit;
}

if ($action === 'update') {
    $member = $data['member'] ?? [];
    $stmt = $pdo->prepare('UPDATE anggota SET username = :u, nama = :n, alamat = :a, email = :e, no_hp = :p, password = :pass WHERE id_anggota = :id');
    $stmt->execute([
        ':u' => $member['username'],
        ':n' => $member['name'],
        ':a' => $member['address'],
        ':e' => $member['email'],
        ':p' => $member['phone'],
        ':pass' => $member['password'],
        ':id' => $member['id'],
    ]);
    echo json_encode(['success' => true]);
    exit;
}

if ($action === 'delete') {
    $id = $data['id'] ?? '';
    $stmt = $pdo->prepare('DELETE FROM anggota WHERE id_anggota = :id');
    $stmt->execute([':id' => $id]);
    echo json_encode(['success' => true]);
    exit;
}

echo json_encode(['success' => false, 'message' => 'Aksi tidak valid']);
