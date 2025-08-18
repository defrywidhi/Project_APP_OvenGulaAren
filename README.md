# Panduan Lengkap Proyek APP Gula Aren

Selamat datang di project app pertama! Dokumen ini adalah buku panduan yang dibutuhkan untuk bekerja di proyek ini. Baca dengan teliti dari awal sampai akhir, dan jadikan dokumen ini sebagai acuan setiap kali kalian ragu.

**Tujuan kita:** Bekerja bersama secara rapi, efisien, dan tanpa stres.

##  Persiapan Awal Hanya Dilakukan Sekali

Langkah-langkah ini hanya perlu kamu lakukan saat pertama kali bergabung dengan proyek.

### 1. Pastikan Peralatanmu Siap
- **Git:** Pastikan Git sudah ter-install di komputermu. Buka terminal/CMD, ketik `git --version`. Jika muncul versi, berarti aman. Jika tidak, install dulu git di laptop.
- **Flutter SDK:** Pastikan kamu sudah bisa menjalankan perintah `flutter doctor` tanpa ada error kritis.

### 2. Unduh Proyek dari GitHub (Clone)

Cari lokasi di laptop di mana ingin menyimpan proyek ini. Buka terminal di lokasi tersebut dan jalankan perintah ini.

# Ganti <URL_REPOSITORY> dengan URL SSH atau HTTPS dari halaman GitHub ini

    'git clone <URL_REPOSITORY>'

Sekarang folder ini sudah berisi seluruh proyek. Masuklah ke folder tersebut dengan `cd nama-folder-proyek`.

### 4. Siapkan Proyek Flutter

Setelah masuk ke folder proyek, jalankan perintah ini untuk mengunduh semua *package* yang dibutuhkan oleh Flutter.

    'flutter pub get'

**Selamat\! Persiapan selesai.saatnya melanjutkan untuk mulai bekerja\!**


## Bab 1: Alur Kerja dari Awal Sampai Akhir

Ini adalah alur kerja yang akan dilakukan untuk **SETIAP TUGAS**, baik itu membuat fitur baru, memperbaiki bug, atau sekadar mengubah teks. Mari kita ambil contoh: **"Kamu mendapat tugas membuat Halaman Login."**

### catatan 1: Memulai pekerjaan dengan Halaman (project) yang Sama (Sinkronisasi)

Sebelum menulis kode, pastikan project saat adalah edisi terbaru.

  **Tujuan:** Mengambil semua progres terbaru dari tim yang sudah digabung ke *branch* utama (`finalisasi`).

  **Perintahnya:**

    # 1. Pindah ke branch utama

    'git checkout finalisasi'

    # 2. Ambil semua data terbaru dari server

    'git pull origin finalisasi'

    Sekarang, kode dijamin sudah yang terbaru.

### catatan 2: Membuka Halaman (project) Kosong (Membuat Branch Baru)

Kita tidak akan pernah menulis langsung di project utama. Kita akan menulis di "kertas buram" kita sendiri terlebih dahulu.

  **Tujuan:** Membuat ruang kerja yang aman dan terisolasi untuk tugas Halaman Login.

  **Perintahnya:**

    # Buat branch baru dan langsung pindah ke dalamnya

    'git checkout -b <nama_branch_baru>'

    'git checkout -b feature/halaman-login'
    
    Perhatikan penamaannya: `tipe/deskripsi-tugas`. Ini membantu kita merapikan *branch*.

### catatan 3: Menulis Cerita (Coding & Menyimpan Progres)

Inilah saatnya bekerja. Buka VS Code, buat file, tulis kode, dan jalankan aplikasi. Selama bekerja, simpan progresmu secara berkala.

  **Tujuan:** Membuat "checkpoint" atau titik simpan agar kamu bisa kembali jika terjadi kesalahan. Lakukan *commit* sesering mungkin untuk setiap perubahan kecil yang berarti.

  **Perintahnya:**

    # 1. Untuk melihat file apa saja yang sudah kamu ubah (opsional tapi berguna)

    'git status'

    # 2. Pilih semua file yang ingin kamu masukkan ke checkpoint

    'git add .'

    # 3. Buat checkpoint dengan pesan yang jelas

    'git commit -m "feat: membuat struktur dasar UI halaman login"'

    Ulangi Langkah 3 ini setiap kali kamu menyelesaikan bagian kecil dari tugasmu.

### catatan 4: Mengirim Perbaikan ke Github (Push)

Setelah kamu merasa progres sudah cukup dan siap untuk dibagikan, kirimkan ke GitHub.

  **Tujuan:** Agar *branch* dan semua *commit* bisa dilihat oleh tim di GitHub.

  **Perintahnya:**

    # Untuk push pertama kali, gunakan -u agar terhubung otomatis

    'git push -u origin <branch>'

    'git push -u origin feature/halaman-login'

    # Untuk push berikutnya di branch yang sama, cukup:

    'git push'

    # untuk mengecek branch yang sedang digunakan

    'git branch'

### catatan 5: Mengajukan permintaan agar perbaikan di setujui (Membuat Pull Request)

Ini adalah langkah formal untuk meminta agar hasil kerjamu digabungkan ke (`finalisasi`).

1.  Buka halaman repositori ini di browser. Kamu akan melihat notifikasi berwarna kuning tentang *branch* barumu.
2.  Klik tombol hijau **"Compare & pull request"**.
3.  **Judul:** Beri judul yang jelas. Awali dengan tipe perubahan. Contoh: `[FEAT] Halaman Login Pengguna`.
4.  **Deskripsi:** Jelaskan secara singkat apa yang kamu lakukan, kenapa, dan bagaimana. Jika ada gambar, lampirkan.
5.  **Reviewers:** Di panel kanan, pilih teman yang kamu minta untuk memeriksa kodemu.
6.  Klik **"Create pull request"**.

### catatan 6: Proses Revisi (Merespon Feedback)

Sangat normal jika temanmu memberikan masukan atau meminta perbaikan di PR-mu.

  **Skenario:** Temanmu berkomentar, "Tombolnya tolong ganti warna jadi biru."

  **Yang Harus Kamu Lakukan:**
  
    # 1.  **Tidak perlu buat PR baru\!** Tetaplah bekerja di *branch*-mu (`feature/halaman-login`).
    # 2.  Buka kodemu, ganti warna tombolnya.
    # 3.  Simpan perubahan tersebut dengan *commit* baru:

        'git add .'

        'git commit -m "fix: mengubah warna tombol login sesuai feedback"'

    # 4.  *Push* lagi seperti biasa:

        'git push'

    # 5.  Maka Pull Request di GitHub akan otomatis ter-update dengan perubahan barumu.

### catatan 7: Perubahan diterima\! (Proses Merge)

Setelah semua revisi selesai dan temanmu memberikan "Approve", salah satu dari kalian (biasanya pengelola atau yang me-review) akan menekan tombol hijau **"Merge pull request"** di GitHub.

  **Artinya:** Selamat\! perbaikan yang dilakukan sudah benar dan sudah di gabungkan ke (`finalisasi`).

### Tambahan: Merapikan Meja Kerja (Pembersihan)

Setelah perbaikan selesai, hapus branch sebelumnya sudah tidak diperlukan lagi.

  **Tujuan:** Menjaga daftar *branch* di komputermu tetap bersih dan rapi.
  **Perintahnya:**

    # 1. Kembali ke project utama

    'git checkout finalisasi'

    # 2. Hapus (branch) yang sudah tidak terpakai
    
    'git branch -d feature/halaman-login'

**Siklus Selesai\!** Untuk tugas berikutnya, ulangi lagi dari awal

Selamat bekerja, tim\! Jangan ragu untuk bertanya.