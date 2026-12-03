# Rencana pipeline AI ZCLIP

Input: file video lokal yang pengguna punya hak untuk proses.

1. Validasi file, durasi, ukuran, dan format.
2. Ekstrak audio dengan FFmpeg.
3. Transkripsi audio menggunakan Whisper.
4. Pecah transkrip menjadi segmen berbasis jeda dan timestamp.
5. Beri skor segmen: hook, kejelasan konteks, emosi/energi, kelengkapan kalimat, dan potensi berdiri sendiri.
6. Gabungkan segmen berdekatan menjadi kandidat klip 30/60/90 detik.
7. Tampilkan kandidat untuk ditinjau pengguna; jangan klaim prediksi viral pasti.
8. Crop/reframe 9:16, buat subtitle SRT/ASS, render overlay, lalu ekspor MP4.

Kualitas AI harus diuji dengan video contoh yang pengguna punya izin untuk gunakan. Semua hasil potongan perlu bisa diedit ulang oleh pengguna.
