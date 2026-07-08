# PRODUCT REQUIREMENTS DOCUMENT (PRD)

## Sistem Informasi Manajemen Pelanggan (Sistem Keanggotaan)
* **Versi Dokumen:** 1.0
* **Tanggal:** 4 Juli 2026
* **Status:** Draft
* **Disusun oleh:** Pengembang Aplikasi Penjualan
* **Target Platform:** Web Browser (Desktop & Mobile)

---

## 1. Latar Belakang
Toko Penjualan memerlukan sebuah sistem informasi terpusat yang dapat mengelola data pelanggan (*member*) secara digital, terstruktur, dan terdokumentasi dengan baik. Saat ini, pencatatan data pelanggan untuk keperluan program loyalitas, promosi, dan rekam jejak pengiriman barang masih berpotensi dilakukan secara manual atau terpisah-pisah di berbagai platform, sehingga menyulitkan pihak manajemen toko dalam memantau, memperbarui, dan mengarsipkan informasi pelanggan dengan efisien.

Sistem ini dirancang sebagai platform terpusat berbasis web yang memungkinkan pelanggan mendaftarkan diri secara mandiri dengan mengisi data penting seperti Username, Nama, Alamat Lengkap, Email, Nomor Handphone, dan Kata Sandi (Password). Di sisi lain, pihak manajemen (Admin) dapat langsung memantau, memvalidasi, dan mengelola seluruh database anggota demi mendukung efektivitas operasional bisnis dan penjualan.

---

## 2. Tujuan
* Menyediakan platform digital terpusat untuk pendaftaran anggota (*member*) baru secara mandiri dan online.
* Memudahkan pelanggan dalam mengelola, meninjau, dan memperbarui informasi profil mereka (terutama alamat pengiriman dan nomor kontak).
* Memudahkan Admin dalam melakukan pemantauan, pencarian, dan pengelolaan data master pelanggan (CRUD) secara terstruktur melalui satu panel khusus.
* Menjamin keamanan data kredensial pelanggan melalui penerapan enkripsi kata sandi yang standar dan aman.

---

## 3. Ruang Lingkup (Scope)

### 3.1 Termasuk dalam Lingkup (In Scope)
* **Pendaftaran Akun:** Formulir mandiri bagi pelanggan baru untuk mengisi data Username, Nama, Alamat, Email, No HP, dan Password.
* **Autentikasi & Otorisasi:** Sistem Login dan Logout berbasis peran (*Role-Based Access Control* / RBAC) untuk memisahkan hak akses halaman antara **Pelanggan** dan **Admin**.
* **Dashboard Pelanggan:** Halaman khusus bagi anggota terdaftar untuk melihat ringkasan profil pribadi dan memperbarui data alamat atau kontak mereka.
* **Panel Administrasi:** Halaman khusus Admin yang memuat tabel ringkasan seluruh pelanggan terdaftar beserta fungsi pencarian dan pengelolaan data.
* **Manajemen Data Anggota (CRUD):** Kemampuan bagi Admin untuk menambah akun anggota secara manual, mengubah informasi anggota, atau menghapus akun anggota yang sudah tidak aktif.

### 3.2 Di Luar Lingkup (Out of Scope) - Fase 1
* Sistem keranjang belanja (*shopping cart*) dan pemesanan produk secara langsung di web.
* Integrasi otomatis dengan kurir eksternal (JNE, J&T, POS Indonesia) untuk cek ongkos kirim.
* Integrasi dengan gerbang pembayaran (*payment gateway*) otomatis.
* Sistem perhitungan poin belanja otomatis (*loyalty rewards*).
* Pengiriman notifikasi OTP atau konfirmasi pendaftaran melalui WhatsApp Gateway atau SMS Gateway.

---

## 4. Pengguna & Peran (User Roles)

| Role | Deskripsi | Hak Akses Utama |
| :--- | :--- | :--- |
| **Pelanggan** | Pengguna luar toko yang mendaftarkan diri sebagai anggota resmi toko untuk mendapatkan benefit keanggotaan. | - Registrasi akun baru secara mandiri.<br>- Login ke dalam sistem.<br>- Melihat halaman Dashboard Profil pribadi.<br>- Memperbarui data profil (Alamat, No HP, Email, Password).<br>- Melakukan Logout. |
| **Admin** | Pengelola sistem utama sekaligus pemilik atau staf operasional Toko Penjualan. | - Login ke halaman panel Admin.<br>- Memonitor seluruh aktivitas pendaftaran anggota baru secara *real-time*.<br>- Melihat data lengkap anggota dalam bentuk tabel terstruktur.<br>- Melakukan operasi CRUD (Tambah manual, Edit, Hapus) pada data anggota.<br>- Melakukan Logout. |

---

## 5. Alur Bisnis (Business Process)

### 5.1 Alur Pendaftaran & Login Pelanggan
1. Pelanggan membuka website toko penjualan dan menavigasi ke halaman form pendaftaran (`form-pendaftaran.php`).
2. Pelanggan mengisi seluruh kolom inputan: Username, Nama, Alamat, Email, No HP, dan Password, lalu menekan tombol *Submit*.
3. Sistem menerima data inputan, memeriksa keunikan Username dan Email di database, mengenkripsi password, lalu menyimpan data baru tersebut.
4. Pelanggan secara otomatis dialihkan ke halaman login (`login.php`) dengan pesan sukses.
5. Pelanggan memasukkan Username/Email dan password mereka untuk masuk ke sistem.
6. Setelah data divalidasi dan cocok, sistem membuat *session* aktif dan mengarahkan pelanggan ke halaman utama mereka (`dashboard.php`).

### 5.2 Alur Monitoring & Pengelolaan oleh Admin
1. Admin mengakses halaman login khusus admin dan memasukkan kredensial admin.
2. Setelah login sukses, sistem menampilkan halaman dashboard panel admin (`admin.php`).
3. Sistem secara otomatis menyajikan tabel berisi seluruh daftar pelanggan yang sudah terdaftar di database.
4. Admin dapat melakukan pencarian pelanggan berdasarkan nama atau username.
5. Jika ada kesalahan penulisan alamat dari pelanggan, Admin dapat menekan tombol edit untuk memperbarui data tersebut.
6. Admin berhak menghapus akun pelanggan jika ditemukan adanya kecurangan atau akun fiktif.

---

## 6. Kebutuhan Fungsional (Functional Requirements)

| ID | Modul | Kebutuhan Fungsional | Role |
| :--- | :--- | :--- | :--- |
| **FR-01** | Autentikasi | Sistem harus dapat memproses registrasi akun pelanggan baru dengan validasi username dan email yang unik (tidak boleh duplikat). | Pelanggan |
| **FR-02** | Autentikasi | Sistem harus dapat memproses login dan logout untuk Pelanggan dan Admin, serta mengarahkan mereka ke halaman yang sesuai dengan hak aksesnya. | Semua |
| **FR-03** | Dashboard Profil | Sistem harus menampilkan data profil pribadi pelanggan secara lengkap dan menyediakan form untuk memperbarui data tersebut. | Pelanggan |
| **FR-04** | Panel Admin | Sistem harus menampilkan tabel data seluruh pelanggan terdaftar yang memuat kolom ID, Username, Nama, Alamat, Email, No HP, dan Tanggal Daftar. | Admin |
| **FR-05** | Manajemen Data | Admin harus dapat menambahkan data anggota baru secara langsung dari panel admin, serta melakukan pembaruan (Edit) dan penghapusan (Delete) data anggota. | Admin |

---

## 7. Kebutuhan Non-Fungsional (Non-Functional Requirements)

| Kategori | Kebutuhan |
| :--- | :--- |
| **Performa** | Halaman website (form pendaftaran, form login, dashboard) harus dapat dimuat dengan cepat, maksimal dalam waktu 3 detik pada kondisi jaringan internet standar. |
| **Keamanan** | - Password pengguna tidak boleh disimpan dalam bentuk teks asli (*plain text*), melainkan wajib di-enkripsi menggunakan algoritma hashing bawaan PHP yang aman (`password_hash` dengan algoritma BCRYPT).<br>- Seluruh inputan dari form wajib melalui proses sanitasi dan validasi guna mencegah celah keamanan *SQL Injection* dan *Cross-Site Scripting* (XSS). |
| **Skalabilitas** | Struktur dan skema database dirancang modular sehingga memudahkan penambahan tabel baru di masa mendatang, seperti tabel `produk`, `kategori`, dan `transaksi_penjualan` tanpa mengganggu struktur tabel pelanggan yang sudah berjalan. |
| **Kompatibilitas**| Desain antarmuka (UI) harus responsif menggunakan kerangka kerja CSS modern (seperti Bootstrap atau Tailwind CSS) sehingga nyaman diakses melalui browser desktop maupun layar ponsel pintar (*mobile-friendly*). |
| **Ketersediaan** | Sistem harus dapat diakses secara stabil dalam lingkungan lokal (*localhost*) menggunakan paket server XAMPP/Laragon, serta siap untuk disebarkan (*deployment*) ke layanan web hosting publik. |
| **Audit Trail** | Sistem wajib merekam waktu pendaftaran setiap pelanggan secara otomatis dengan memanfaatkan tipe data TIMESTAMP (`tanggal_daftar`) pada database. |

---

## 8. Struktur Data Utama (Entitas)

Berikut adalah rancangan entitas tabel data utama yang menjadi pondasi penyimpanan pada database sistem keanggotaan ini:

| Entitas | Atribut | Tipe Data | Keterangan / Relasi |
| :--- | :--- | :--- | :--- |
| **anggota** | `id_anggota`<br>`username`<br>`nama`<br>`alamat`<br>`email`<br>`no_hp`<br>`password`<br>`role`<br>`tanggal_daftar` | INT (Auto Increment, PK)<br>VARCHAR(50) (Unique, Not Null)<br>VARCHAR(100) (Not Null)<br>TEXT (Not Null)<br>VARCHAR(100) (Unique, Not Null)<br>VARCHAR(15) (Not Null)<br>VARCHAR(255) (Not Null)<br>ENUM('admin', 'pelanggan')<br>TIMESTAMP (Default CURRENT_TIMESTAMP) | Menyimpan data otentikasi login, profil lengkap, jenis hak akses pengguna, serta waktu pembuatan akun untuk keperluan audit. |

---

## 9. Spesifikasi Teknis (Tech Stack)

| Komponen | Teknologi | Deskripsi |
| :--- | :--- | :--- |
| **Backend & Web Server** | PHP Native (Prosedural / OOP) | Digunakan untuk mengolah logika bisnis aplikasi, menangani kiriman data form, manajemen session, dan interaksi database. |
| **Database** | MySQL | Digunakan sebagai basis data relasional untuk menyimpan tabel `anggota`. |
| **Konektor Database** | Ekstensi `mysqli` atau `PDO` | Driver penghubung aman antara skrip PHP dengan server MySQL. |
| **Frontend UI** | HTML5, CSS3, JavaScript (Opsional), Bootstrap 5 / Tailwind CSS | Digunakan untuk menyusun layout halaman agar rapi, modern, dan responsif sesuai dengan tampilan form pendaftaran. |
| **Mekanisme Keamanan** | `password_hash()` & `password_verify()` | Fungsi standar industri di PHP untuk mengamankan dan mencocokkan kata sandi pengguna secara searah (*one-way hashing*). |

---

## 10. Asumsi & Batasan
* **Keunikan Data:** Satu alamat Email dan satu Username hanya dapat digunakan untuk mendaftarkan satu akun anggota saja di dalam sistem.
* **Aktivasi Akun:** Akun pelanggan yang baru mendaftar langsung berstatus aktif dan dapat digunakan untuk login tanpa perlu melalui proses konfirmasi tautan email aktivasi (Fase 1).
* **Lingkungan Pengembangan:** Aplikasi dibangun, dikonfigurasi, dan diuji pertama kali di lingkungan server lokal (*localhost*) sebelum diunggah ke server produksi.

---

## 11. Kriteria Keberhasilan (Success Metrics)
* Pelanggan dapat mengisi formulir pendaftaran dan mengirimkan data tanpa adanya kendala atau pesan kesalahan sistem (*error database*).
* Seluruh data yang diinput pada form tersimpan secara utuh, presisi, dan terenkripsi dengan benar di dalam database MySQL.
* Sistem login berfungsi dengan akurat, di mana pelanggan dialihkan ke halaman profil pribadi mereka dan Admin dialihkan ke panel manajemen data secara terpisah.
* Admin dapat melakukan penambahan, perubahan, dan penghapusan data anggota secara *real-time* dari halaman panel administrasi.

---

## 12. Pertanyaan Terbuka (Open Questions)
* Apakah ke depannya Admin membutuhkan fitur tambahan untuk mengekspor seluruh database daftar pelanggan ke dalam format berkas dokumen eksternal seperti Excel (.xlsx) atau PDF (.pdf)?
* Apakah tingkatan akun pelanggan perlu dibagi lagi menjadi beberapa kategori khusus (misalnya: Pelanggan Reguler, Reseller, atau VIP Member) untuk mendukung skema potongan harga yang berbeda?
