# Wake Up Supabase (`wakeup_sb`)

Otomasi harian untuk menjaga project Supabase free-tier tetap aktif menggunakan aktivitas tulis nyata (`INSERT` harian + `DELETE` retensi) ke tabel khusus `wakeup_sb` melalui GitHub Actions.

---

## 1. Membuat Tabel `wakeup_sb`

### Opsi Manual (Supabase Dashboard SQL Editor)
1. Buka **Supabase Dashboard** → pilih project Anda → **SQL Editor**.
2. Salin seluruh isi file migrasi (`supabase/migrations/0001_create_wakeup_sb.sql` atau `sql/create_wakeup_sb.sql`).
3. Tempel ke SQL Editor lalu klik **Run**.
4. Jika menggunakan `anon` key (Opsi B), pastikan policy `INSERT` dan `DELETE` pada bagian bawah file SQL ikut dijalankan (uncomment). Jika menggunakan `service_role` key (Opsi A, rekomendasi), biarkan RLS aktif tanpa policy publik.

### Opsi Supabase CLI
Jika repositori menggunakan Supabase CLI:
```bash
supabase db push
```

---

## 2. Menambahkan GitHub Secret `SUPABASE_PROJECTS_JSON`

1. Buka repositori GitHub → **Settings** → **Secrets and variables** → **Actions**.
2. Klik **New repository secret** (pastikan di tab **Secrets**, bukan **Variables** — secret tidak dapat dibaca ulang setelah disimpan).
3. Isi **Name**: `SUPABASE_PROJECTS_JSON`
4. Isi **Value** dengan JSON array berisi daftar project Anda:

```json
[
  {
    "name": "project-a",
    "url": "https://abcdefghijklmno.supabase.co",
    "api_key": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "table": "wakeup_sb",
    "retention_days": 7
  }
]
```

Keterangan field:
- `name` (opsional): label untuk log; jika kosong akan mengambil hostname dari `url`.
- `url` (wajib): URL project Supabase (tanpa trailing slash).
- `api_key` (wajib): `service_role` key (rekomendasi) atau `anon` key (mendukung key lama `anon_key`).
- `table` (opsional): default `wakeup_sb`.
- `retention_days` (opsional): jumlah hari retensi sebelum baris lama dihapus, default `7`.

---

## 3. Test Manual & Verifikasi

1. Buka tab **Actions** di repositori GitHub Anda.
2. Pilih workflow **Wake Up Supabase** → klik **Run workflow**.
3. Setelah selesai, periksa log dan tabel **Wake Up Supabase Summary** pada halaman run (`GITHUB_STEP_SUMMARY`).
4. Buka **Supabase Dashboard** → **Table Editor** → pilih tabel `wakeup_sb`:
   - Setiap hari akan bertambah 1 baris baru dengan `source = 'github-actions'` dan `note = 'SYSTEM_WAKEUP'`.
   - Baris yang lebih tua dari `retention_days` (default 7 hari) akan terhapus otomatis.

---

## 4. Verifikasi Manual via `curl`

Anda dapat menguji endpoint `wakeup_sb` secara langsung dari terminal (ganti URL dan key sesuai project Anda):

```bash
curl -i -X POST "https://abcdefghijklmno.supabase.co/rest/v1/wakeup_sb" \
  -H "apikey: YOUR_SUPABASE_KEY" \
  -H "Authorization: Bearer YOUR_SUPABASE_KEY" \
  -H "Content-Type: application/json" \
  -H "Prefer: return=minimal" \
  -d '{"source":"manual-curl","note":"SYSTEM_WAKEUP"}'
```

Jika berhasil, Supabase akan mengembalikan status `HTTP/2 201` (Created).

---

## 5. Catatan Operasional

- **Delay Cron GitHub**: Jadwal `0 6 * * *` (06:00 UTC / 13:00 WIB) dapat mengalami delay beberapa menit hingga beberapa jam tergantung antrean runner GitHub Actions.
- **Auto-disable 60 Hari Inaktivitas**: GitHub otomatis menonaktifkan scheduled workflow jika repositori tidak memiliki aktivitas commit selama ~60 hari. Jika terjadi, buka tab **Actions** → pilih **Wake Up Supabase** → klik **Enable workflow**.
- **Batas Pause Free-tier**: Supabase free-tier umumnya di-pause setelah ~7 hari tanpa aktivitas, sehingga eksekusi 1x per hari sudah sangat aman.
- **Keamanan `service_role` Key**: Jika memakai `service_role` key, pastikan key tersebut **hanya** disimpan di GitHub Secret (`SUPABASE_PROJECTS_JSON`) dan tidak pernah di-commit ke repositori atau kode frontend.
