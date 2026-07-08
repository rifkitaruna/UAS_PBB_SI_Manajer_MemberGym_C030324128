<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Content-Type');

$pdo = new PDO('mysql:host=127.0.0.1;dbname=si_pelanggan', 'root', '');
$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

$data = json_decode(file_get_contents('php://input'), true) ?? [];
$action = $data['action'] ?? '';

if ($action === 'login') {
    $usernameOrEmail = $data['usernameOrEmail'] ?? '';
    $password = $data['password'] ?? '';

    $stmt = $pdo->prepare('SELECT * FROM anggota WHERE (username = :u OR email = :e) LIMIT 1');
    $stmt->execute([':u' => $usernameOrEmail, ':e' => $usernameOrEmail]);
    $member = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($member && password_verify($password, $member['password'])) {
        echo json_encode(['success' => true, 'member' => [
            'id' => $member['id_anggota'],
            'username' => $member['username'],
            'name' => $member['nama'],
            'address' => $member['alamat'],
            'email' => $member['email'],
            'phone' => $member['no_hp'],
            'password' => $member['password'],
            'role' => $member['role'],
            'tanggalDaftar' => $member['tanggal_daftar'],
        ]]);
    } else {
        echo json_encode(['success' => false]);
    }
    exit;
}

if ($action === 'register') {
    $member = $data['member'] ?? [];
    $stmt = $pdo->prepare('SELECT COUNT(*) FROM anggota WHERE username = :u OR email = :e');
    $stmt->execute([':u' => $member['username'], ':e' => $member['email']]);
    $exists = $stmt->fetchColumn();

    if ($exists) {
        echo json_encode(['success' => false, 'message' => 'Username atau email sudah terdaftar']);
        exit;
    }

    $hash = password_hash($member['password'], PASSWORD_BCRYPT);
    $stmt = $pdo->prepare('INSERT INTO anggota (username, nama, alamat, email, no_hp, password, role) VALUES (:u, :n, :a, :e, :p, :pass, :r)');
    $stmt->execute([
        ':u' => $member['username'],
        ':n' => $member['name'],
        ':a' => $member['address'],
        ':e' => $member['email'],
        ':p' => $member['phone'],
        ':pass' => $hash,
        ':r' => 'pelanggan',
    ]);

    echo json_encode(['success' => true, 'member' => [
        'id' => $pdo->lastInsertId(),
        'username' => $member['username'],
        'name' => $member['name'],
        'address' => $member['address'],
        'email' => $member['email'],
        'phone' => $member['phone'],
        'password' => $hash,
        'role' => 'pelanggan',
        'tanggalDaftar' => date('Y-m-d H:i:s'),
    ]]);
    exit;
}

echo json_encode(['success' => false, 'message' => 'Aksi tidak valid']);
