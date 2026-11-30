# MONJAR 20 kV — Aplikasi HP (PWA + APK)

Paket ini membuat MONJAR 20 kV bisa **dipasang di HP seperti aplikasi**: ikon di layar utama, layar penuh tanpa address bar, logo saat dibuka, dan GPS langsung terbaca. Data tetap langsung dari Google Apps Script, jadi semua update dashboard otomatis ikut.

Isi paket:
- `index.html` — layar pembuka + bingkai aplikasi
- `config.js` — **satu-satunya file yang perlu diubah**
- `manifest.webmanifest`, `sw.js` — syarat agar bisa dipasang
- `icons/` — ikon aplikasi dari logo MONJAR

---

## Langkah 1 — Update Kode.gs & salin URL web app (5 menit)
1. Tempel **Kode.gs** terbaru (berisi `setXFrameOptionsMode(ALLOWALL)`), lalu **Deploy → Manage deployments → Edit (ikon pensil) → Version: New version → Deploy**.
2. Salin **Web app URL** (berakhiran `/exec`).
3. Buka `config.js`, tempel di `EXEC_URL`, simpan.

## Langkah 2 — Online-kan paket (gratis, GitHub Pages, ±10 menit)
1. Buat akun di https://github.com (jika belum). Contoh nama akun: `monjarsbu`.
2. Klik **New repository** → beri nama **persis** `NAMAAKUN.github.io` (contoh: `monjarsbu.github.io`) → **Public** → Create.
   > Nama ini penting agar file `.well-known/assetlinks.json` (untuk APK tanpa address bar) berada di akar domain.
3. Klik **uploading an existing file** → seret **seluruh isi folder ini**, termasuk file `.nojekyll` dan folder `.well-known` → **Commit changes**.
   > Jika file berawalan titik tidak ikut terseret, buat manual: **Add file → Create new file** → ketik `.nojekyll` → Commit.
4. Buka **Settings → Pages** → Source: **Deploy from a branch** → Branch: **main** / **(root)** → Save.
5. Tunggu 1–2 menit. Alamat aplikasi: `https://NAMAAKUN.github.io/`

## Langkah 3 — Pasang di HP (Android)
1. Buka alamat aplikasi di **Google Chrome** HP.
2. Muncul banner **"Pasang MONJAR 20 kV"** → tekan **Pasang**.
   (Atau menu **⋮ → Instal aplikasi / Tambahkan ke layar utama**.)
3. Ikon MONJAR muncul di layar utama. Buka → tampil layar penuh seperti aplikasi.

iPhone: buka di **Safari** → tombol **Bagikan** → **Tambahkan ke Layar Utama**.

## Langkah 4 (opsional) — Jadikan file .APK lewat PWABuilder
1. Buka https://www.pwabuilder.com → masukkan `https://NAMAAKUN.github.io/` → **Start**.
2. Tunggu hasil pemeriksaan (Manifest, Service Worker, Security harus terdeteksi) → **Package For Stores**.
3. Pada **Android** → **Generate Package** → isi opsi:
   - **Package ID**: `com.monjar20kv.sbu` (huruf kecil, unik, JANGAN diubah di versi berikutnya)
   - **App name**: `MONJAR 20 kV` • **Short name**: `MONJAR 20kV`
   - **Version**: `1.0.0` • **Version code**: `1` (naikkan +1 setiap update APK)
   - **Display mode**: `Standalone` • **Location delegation**: **aktifkan** (agar GPS jalan)
   - **Signing key**: **New** (isi nama/organisasi, password diisi otomatis atau buat sendiri)
4. **Download** ZIP. Isinya biasanya: `.apk` (pasang langsung), `.aab` (Play Store), `assetlinks.json`, `signing.keystore` + `signing-key-info.txt`.
5. **Hilangkan address bar**: unggah `assetlinks.json` dari ZIP ke folder `.well-known/` di repository GitHub → tunggu 1–2 menit → cek `https://NAMAAKUN.github.io/.well-known/assetlinks.json` bisa dibuka.
6. Kirim `.apk` ke HP (WA/Drive) → buka → izinkan **"Instal dari sumber tidak dikenal"** → Instal → buka MONJAR.
7. **SIMPAN `signing.keystore` + `signing-key-info.txt`** di tempat aman (Drive pribadi). Tanpa file ini, APK tidak bisa di-update dengan tanda tangan yang sama.

---

## Catatan
- **Login Google**: jika web app diatur "Siapa saja yang memiliki Akun Google", pastikan HP sudah login akun Google di Chrome. Bila aplikasi tidak tampil, tombol **"Buka di Browser"** akan muncul otomatis.
- **GPS**: izinkan akses lokasi saat diminta pertama kali. Aktifkan GPS HP untuk akurasi terbaik.
- **Update tampilan/dashboard** cukup di Apps Script seperti biasa — aplikasi di HP otomatis ikut, tidak perlu pasang ulang.
- Mengganti URL web app cukup edit `config.js` di GitHub (aplikasi terpasang ikut berubah).
