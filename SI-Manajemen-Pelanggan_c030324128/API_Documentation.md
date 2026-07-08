# API Documentation - Sistem Manajemen Pelanggan

## Base URL

- Local: `http://127.0.0.1:8000/api`

## Authentication

Semua endpoint yang membutuhkan akses user harus mengirimkan token Bearer Sanctum pada header Authorization.

### Header yang digunakan
```http
Authorization: Bearer <token>
Accept: application/json
Content-Type: application/json
```

### Cara mendapatkan token
Lakukan login terlebih dahulu pada endpoint `/api/login`, lalu gunakan token yang dikembalikan pada response.

---

## 1. Register Pelanggan

### Endpoint
`POST /api/register`

### Request Body
```json
{
  "username": "johndoe",
  "name": "John Doe",
  "alamat": "Jl. Merdeka No. 1",
  "email": "john@example.com",
  "no_hp": "081234567890",
  "password": "password123",
  "password_confirmation": "password123"
}
```

### Response Success
```json
{
  "message": "Pendaftaran berhasil",
  "user": {
    "id": 1,
    "username": "johndoe",
    "name": "John Doe",
    "alamat": "Jl. Merdeka No. 1",
    "email": "john@example.com",
    "no_hp": "081234567890",
    "role": "pelanggan"
  }
}
```

---

## 2. Login

### Endpoint
`POST /api/login`

### Request Body
```json
{
  "login": "john@example.com",
  "password": "password123"
}
```

### Response Success
```json
{
  "message": "Login berhasil",
  "token": "1|abc123xyz456",
  "token_type": "Bearer",
  "user": {
    "id": 1,
    "username": "johndoe",
    "name": "John Doe",
    "email": "john@example.com",
    "role": "pelanggan"
  }
}
```

---

## 3. Logout

### Endpoint
`POST /api/logout`

### Headers
- Authorization: Bearer <token>
- Accept: application/json

### Response Success
```json
{
  "message": "Logout berhasil"
}
```

---

## 4. Melihat Profil Saya

### Endpoint
`GET /api/me`

### Headers
- Authorization: Bearer <token>
- Accept: application/json

### Response Success
```json
{
  "data": {
    "id": 1,
    "username": "johndoe",
    "name": "John Doe",
    "alamat": "Jl. Merdeka No. 1",
    "email": "john@example.com",
    "no_hp": "081234567890",
    "role": "pelanggan"
  }
}
```

---

## 5. Update Profil Saya

### Endpoint
`PUT /api/me`

### Headers
- Authorization: Bearer <token>
- Accept: application/json

### Request Body
```json
{
  "name": "John Doe Updated",
  "alamat": "Jl. Sudirman No. 10",
  "no_hp": "081998877665"
}
```

### Response Success
```json
{
  "message": "Profil berhasil diperbarui",
  "data": {
    "id": 1,
    "username": "johndoe",
    "name": "John Doe Updated",
    "alamat": "Jl. Sudirman No. 10",
    "email": "john@example.com",
    "no_hp": "081998877665",
    "role": "pelanggan"
  }
}
```

---

## 6. Daftar Pelanggan (Admin)

### Endpoint
`GET /api/customers`

### Headers
- Authorization: Bearer <token>
- Accept: application/json
- Harus login sebagai admin

### Response Success
```json
{
  "data": [
    {
      "id": 2,
      "username": "customer1",
      "name": "Customer One",
      "alamat": "Jl. Customer",
      "email": "customer@example.com",
      "no_hp": "082222222222",
      "role": "pelanggan"
    }
  ]
}
```

---

## 7. Tambah Pelanggan (Admin)

### Endpoint
`POST /api/customers`

### Headers
- Authorization: Bearer <token>
- Accept: application/json
- Harus login sebagai admin

### Request Body
```json
{
  "username": "customer2",
  "name": "Customer Two",
  "alamat": "Jl. Baru",
  "email": "customer2@example.com",
  "no_hp": "083333333333",
  "password": "password123"
}
```

### Response Success
```json
{
  "message": "Data pelanggan berhasil ditambahkan",
  "data": {
    "id": 3,
    "username": "customer2",
    "name": "Customer Two",
    "alamat": "Jl. Baru",
    "email": "customer2@example.com",
    "no_hp": "083333333333",
    "role": "pelanggan"
  }
}
```

---

## 8. Lihat Detail Pelanggan (Admin)

### Endpoint
`GET /api/customers/{user}`

### Headers
- Authorization: Bearer <token>
- Accept: application/json
- Harus login sebagai admin

---

## 9. Update Pelanggan (Admin)

### Endpoint
`PUT /api/customers/{user}`

### Headers
- Authorization: Bearer <token>
- Accept: application/json
- Harus login sebagai admin

### Request Body
```json
{
  "alamat": "Jl. Perubahan",
  "no_hp": "084444444444"
}
```

---

## 10. Hapus Pelanggan (Admin)

### Endpoint
`DELETE /api/customers/{user}`

### Headers
- Authorization: Bearer <token>
- Accept: application/json
- Harus login sebagai admin

### Response Success
```json
{
  "message": "Data pelanggan berhasil dihapus"
}
```

---

## Catatan

- Password disimpan dalam bentuk hash menggunakan Laravel.
- Validasi username dan email unik telah diterapkan.
- Role default untuk pendaftaran pelanggan adalah `pelanggan`.
