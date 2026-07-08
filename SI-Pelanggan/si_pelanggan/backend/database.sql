CREATE DATABASE IF NOT EXISTS si_pelanggan;
USE si_pelanggan;

CREATE TABLE IF NOT EXISTS anggota (
  id_anggota INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  nama VARCHAR(100) NOT NULL,
  alamat TEXT NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  no_hp VARCHAR(15) NOT NULL,
  password VARCHAR(255) NOT NULL,
  role ENUM('admin','pelanggan') NOT NULL DEFAULT 'pelanggan',
  tanggal_daftar TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO anggota (username, nama, alamat, email, no_hp, password, role)
VALUES
('admin', 'Admin Toko', 'Jl. Merdeka No. 1', 'admin@tokopenjualan.com', '081111111111', '$2y$10$K1Q5oC62jhtlLhH5fG64EO2y0V4lKj2G1oGnw/3R4fWf4f3C9n9nS', 'admin'),
('rina', 'Rina Wati', 'Jl. Cendana No. 10', 'rina@mail.com', '082222222222', '$2y$10$y6H0F7Yh4C3V8f1eYgkJ9u6N/g7J0P6FQ8M6mCfM0L0pCJk1A0A0S', 'pelanggan');
