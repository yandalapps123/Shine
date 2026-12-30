// =====================================================================
// PENGATURAN APLIKASI MONJAR 20 kV (cukup ubah file ini)
// =====================================================================
// 1. Buka Apps Script > Deploy > Manage deployments > salin "Web app URL"
//    (berakhiran /exec), lalu tempel di bawah ini.
window.MONJAR_CONFIG = {
    EXEC_URL: 'https://script.google.com/a/~/macros/s/AKfycbyFSBqkMjtZV430mUj_CKkbEHuVFUNI9MeHrm8alt_qTohDcw-bzmuF7IS4bO16Rtq9/exec',

  // Cadangan bila web app tidak bisa tampil di dalam aplikasi
  // (misalnya akun Google belum login): tombol "Buka di Browser".
  SITES_URL: 'https://sites.google.com/view/monjar20kv/monjar-20kv',

  // Batas waktu (ms) menunggu aplikasi tampil sebelum menawarkan "Buka di Browser"
  LOAD_TIMEOUT_MS: 25000
};
