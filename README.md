# ZCLIP Android Cloud Build Starter

Starter UI Flutter untuk ZCLIP. Ini belum merupakan AI video editor lengkap: backend hanya memvalidasi URL YouTube dan tidak mengunduh video. Pemrosesan klip AI, subtitle render, overlay, serta ekspor video harus dikembangkan pada tahap berikutnya.

## Build APK dari HP menggunakan GitHub Actions

1. Ekstrak ZIP ini di HP (aplikasi Files biasanya bisa mengekstrak ZIP).
2. Buat repository GitHub bernama `zclip`.
3. Upload seluruh ISI folder ini ke repository, termasuk folder tersembunyi `.github`.
4. Buka tab **Actions** di repository dan aktifkan Actions jika diminta.
5. Workflow `Build ZCLIP Android APK` berjalan otomatis setelah file di-push. Bisa juga pilih workflow lalu **Run workflow**.
6. Setelah selesai, buka run terbaru, cari bagian **Artifacts**, lalu unduh `zclip-android-apk`.
7. Ekstrak ZIP artifact dan ambil `app-release.apk` untuk dipasang pada HP.

## Catatan untuk upload melalui Chrome Android
- Aktifkan tampilan desktop dari menu Chrome jika tombol upload folder tidak terlihat.
- Jika GitHub tidak menerima upload folder sekaligus, buat struktur folder dan unggah file satu per satu melalui **Add file → Upload files**.
- Pastikan `.github/workflows/build.yml` ikut terunggah. Folder `.github` terkadang tersembunyi di file manager; aktifkan "show hidden files" atau buat file workflow langsung di GitHub lewat **Add file → Create new file** dan isi nama `.github/workflows/build.yml`.
- Repository Public membuat source code dapat dilihat orang lain. Jangan taruh token rahasia atau data pribadi di sana.

## Menjalankan backend lokal (pengembangan)
Di komputer:
```bash
cd backend
python -m venv .venv
pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8000
```
APK hasil build belum terhubung ke server online. Alamat default aplikasi saat ini untuk Android Emulator, bukan server publik.

## Penggunaan video
Jangan mengunduh atau mengedit video YouTube tanpa hak/izin. Gunakan video sendiri atau video yang pengguna berwenang untuk proses. URL YouTube pada starter ini hanya divalidasi; tidak ada pengunduhan.
