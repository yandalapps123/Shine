# SHINE Android (Flutter)

Aplikasi Android SHINE. Isinya memuat https://yandalapps123.github.io/Shine/, jadi setiap deploy Apps Script langsung ikut tanpa membuat APK baru.

## Fitur aplikasi
- Ikon dan splash screen logo SHINE, nama aplikasi "SHINE"
- Upload foto dari form: pilih **Kamera** atau **Galeri**; file lain lewat pemilih file
- Izin lokasi untuk peta, izin kamera untuk foto
- Link WhatsApp, telepon, Google Maps, dan situs luar dibuka di aplikasinya masing-masing
- Tombol kembali Android = kembali ke halaman sebelumnya; di halaman awal muncul konfirmasi keluar
- Layar "Tidak ada koneksi" dengan tombol Coba lagi

## Cara build (tanpa install apa pun di laptop)
1. Upload folder `android_app/` dan `.github/` ke repo GitHub `yandalapps123/Shine`
   (GitHub > Add file > Upload files, seret kedua folder, Commit).
2. Isi 4 Secret dari file `KUNCI_APK_SHINE_RAHASIA.txt`:
   Settings > Secrets and variables > Actions > New repository secret.
3. Buka tab **Actions** > **Build SHINE APK** > **Run workflow**. Tunggu sekitar 8–12 menit.
4. APK muncul di **Releases** (sisi kanan halaman repo) dengan nama `SHINE.apk`.
   Link tetap untuk versi terbaru:
   https://github.com/yandalapps123/Shine/releases/latest/download/SHINE.apk

Setiap kali isi folder `android_app/` diubah dan di-commit, APK baru dibuat otomatis.

## Mengganti alamat SHINE
Ubah `kStartUrl` di `lib/main.dart`, commit, lalu APK baru dibuat otomatis.
