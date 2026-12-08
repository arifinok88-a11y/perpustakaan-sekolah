# Manajemen Perpustakaan Sekolah

Aplikasi web responsif untuk mengelola buku, anggota, peminjaman, pengembalian, jatuh tempo, keterlambatan, dan laporan.

## Fitur dalam paket
- Dashboard koleksi, anggota, peminjaman aktif, dan keterlambatan.
- CRUD buku dan anggota (siswa/guru), pencarian langsung.
- Impor/ekspor Excel buku dan anggota.
- Transaksi peminjaman dan pengembalian dengan tanggal jatuh tempo.
- Stok berkurang/bertambah otomatis melalui fungsi database atomik.
- Riwayat dan rekap keterlambatan.
- Cetak kartu anggota dan laporan PDF/Excel.
- Pengaturan nama sekolah, petugas, lama pinjam, dan batas buku.
- Tampilan responsif untuk HP dan desktop.

## Menjalankan aplikasi
1. Buat project di https://supabase.com.
2. Buka SQL Editor, jalankan seluruh isi `supabase/schema.sql`.
3. Di Authentication > Users, buat akun petugas (email dan password).
4. Salin `.env.example` menjadi `.env`, isi `VITE_SUPABASE_URL` dan `VITE_SUPABASE_ANON_KEY` dari Project Settings > API.
5. Instal Node.js versi LTS, lalu dari folder proyek:
   ```bash
   npm install
   npm run dev
   ```
6. Buka alamat lokal yang ditampilkan Vite. Login Supabase perlu ditambahkan sebelum produksi; saat ini aplikasi memakai anon key dan tabel RLS hanya mengizinkan role `authenticated`. Untuk pemakaian sekolah, aktifkan alur login Supabase Auth dan sesi pengguna sebelum mengoperasikan data.

## Catatan penting sebelum dipakai operasional
Paket ini adalah source code siap dikonfigurasi, bukan situs yang sudah di-hosting. Database permanen berada di Supabase setelah project dibuat dan SQL dijalankan. Aplikasi belum memiliki layar login/role; tambahkan Supabase Auth (email/password) sebelum deployment publik. Jangan pernah menaruh `service_role` key di frontend. Gunakan hanya anon/publishable key. Untuk produksi, tambahkan kebijakan RLS berbasis role, validasi impor, audit log, backup terjadwal, serta bucket Storage privat untuk sampul/logo.

## Impor Excel
Gunakan baris header dengan nama kolom database:
- Buku: `code`, `title`, `category`, `author`, `publisher`, `year`, `stock`, `cover_url`
- Anggota: `member_code`, `name`, `member_type`, `class_name`, `phone`, `email`

`code` dan `member_code` harus unik. Impor memakai upsert berdasarkan kode tersebut.
