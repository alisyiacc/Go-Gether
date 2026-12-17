# Dokumentasi API GOGether

Base URL (lokal): `http://127.0.0.1:8000/api`

Format: JSON. Header yang dipakai:

- `Accept: application/json`
- `Authorization: Bearer <token>` (untuk endpoint yang butuh login)

## Autentikasi

| Method | Endpoint | Fungsi | Login? |
|---|---|---|---|
| POST | `/register` | Daftar akun baru, mengembalikan token | Tidak |
| POST | `/login` | Login, mengembalikan token | Tidak |
| POST | `/logout` | Logout (hapus token) | Ya |
| GET | `/me` | Data user, status seller, GO milik & GO yang diikuti | Ya |
| GET | `/user` | Sama seperti `/me` | Ya |
| PUT | `/user/profile` | Ubah profil user | Ya |

## GO Group

| Method | Endpoint | Fungsi | Login? |
|---|---|---|---|
| GET | `/go-groups` | Daftar semua GO | Tidak |
| GET | `/go-groups/{goGroup}` | Detail satu GO | Tidak |
| POST | `/go-groups/{goGroup}/join` | Gabung ke GO | Ya |
| POST | `/go-groups/{goGroup}/leave` | Keluar dari GO | Ya |
| POST | `/go-groups/{goGroup}/avatar` | Ganti foto profil GO | Ya |
| POST | `/go-groups/{goGroup}/photos` | Tambah foto GO | Ya |

## Chat

| Method | Endpoint | Fungsi | Login? |
|---|---|---|---|
| GET | `/go-groups/{goGroup}/messages` | Ambil pesan di room GO | Ya |
| POST | `/go-groups/{goGroup}/messages` | Kirim pesan (teks/gambar) | Ya |

## Review

| Method | Endpoint | Fungsi | Login? |
|---|---|---|---|
| GET | `/go-groups/{goGroup}/reviews` | Daftar review GO | Tidak |
| POST | `/go-groups/{goGroup}/reviews` | Tulis review | Ya |

## Seller

| Method | Endpoint | Fungsi | Login? |
|---|---|---|---|
| POST | `/seller/register` | Daftar jadi seller (upload KTP) | Ya |
| POST | `/seller/go-groups` | Buat GO baru | Ya |

## Informasi Beranda

| Method | Endpoint | Fungsi | Login? |
|---|---|---|---|
| GET | `/events` | Daftar event | Tidak |
| GET | `/notifications` | Daftar notifikasi | Ya |
| POST | `/notifications/read-all` | Tandai semua notifikasi dibaca | Ya |

## Contoh

Login:

```
POST /api/login
{ "email": "user@example.com", "password": "rahasia" }
```

Respons:

```
{ "message": "Login berhasil", "token": "...", "user": { ... },
  "is_seller": false, "owned_groups": [], "joined_groups": [] }
```