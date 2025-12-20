LAPORAN TUGAS AKHIR MATA KULIAH PEMROGRAMAN MOBILE


# KELOMPOK 4
Alma Murael Gultom | 241712049
Fryana Gultom | 241712054
Adelia Deswita Simbolon | 241712066
Rimma Nababan |  241712074
Ingrid Sitanggang | 241712080


# #Deskripsi Aplikasi:
Stockly adalah aplikasi mobile yang dirancang untuk membantu pengguna dalam mengelola stok barang secara mudah, cepat, dan efisien. Aplikasi ini memudahkan pencatatan barang masuk dan keluar, memantau ketersediaan stok secara real-time, serta membantu mencegah kekurangan atau kelebihan stok.

Dengan antarmuka yang sederhana dan intuitif, Stockly cocok digunakan oleh pelaku usaha kecil hingga menengah, mahasiswa, maupun individu yang membutuhkan sistem pengelolaan inventaris yang praktis langsung dari perangkat mobile. Stockly hadir sebagai solusi modern untuk manajemen stok yang lebih terorganisir dan terkontrol.


## fitur pada Stockly:
BERANDA
1. Fitur pantau audit dan penyesuaian stok (misal jika ada barang yang mau direturn atau rusak)
2. Hapus barang (jika ada barang yg sudah tidak tersedia)
3. Notifikasi stok barang menipis (nontifikasi peringatan akan muncul jika stok barang sudah 30)
 
TAMBAH STOK BARANG YG SUDAH ADA
1. Bisa menambah stok barang dengan mengisi form informasi barang ( seperti tanggal input, jumlah stok yang bertambah, tgl kadaluarsa dll)

TAMBAH BARANG BARU
1. Menambah produk baru dengan mengisi data-data yang dibutuhkan ( misal nama barang, jenis barang, jumlah stok dll)
2. Upload gambar produk

ANALISIS
1. Terdapat grafik pergerakan stok barang
2. Ada informasi jumlah keseluruhan stok yang masuk dan stok keluar
3. Ada informasi waktu update terakhir barang (tanggal terakhir kali menambahkan stok)

PROFILE
1. Bisa mengubah informasi akun
2. Bisa ubah kata sandi akun
3. Bisa logout dan dapat login ke akun baru tidak hanya 1 akun

## Technical Stack Application
**UI/UX Design**: Figma  
Digunakan untuk merancang tampilan antarmuka dan alur aplikasi sebelum proses pengkodean dilakukan.

**Framework**: Flutter 3.38.1
Digunakan sebagai framework utama dalam pengembangan aplikasi mobile dengan pendekatan single codebase.

**Programming Language**: Dart  
Bahasa pemrograman utama yang digunakan dalam pengembangan aplikasi Flutter.

**UI Design**: Material Design  
Digunakan sebagai pedoman desain antarmuka agar aplikasi memiliki tampilan yang konsisten dan sesuai standar Android.

**State Management**: Stateful Widget  
Digunakan untuk mengelola perubahan data dan tampilan aplikasi secara dinamis.

**Backend**: PHP  
Digunakan untuk membangun API yang berfungsi sebagai penghubung antara aplikasi mobile dan database.

**Database**: MySQL (phpMyAdmin)  
Digunakan untuk menyimpan dan mengelola data stok barang.

**API Communication**: HTTP Request (REST API)  
Digunakan untuk pertukaran data antara aplikasi Flutter dan backend PHP.

**Platform**: Android  

**IDE / Code Editor**: Visual Studio Code  

**Emulator**: Android Emulator  


##  Cara Menjalankan Aplikasi (How to Run Application)

Langkah-langkah untuk menjalankan aplikasi Stockly adalah sebagai berikut:

1. Pastikan Flutter SDK telah terpasang pada perangkat->flutter --version
2. Clone repository aplikasi -> git clone https://github.com/AdeliaDeswitaSimbolon04/Stockly.git
3. Masuk ke direktori project -> cd stockly
4. Install seluruh dependencies yang dibutuhkan -> flutter pub get
5. Pastikan emulator atau perangkat Android telah terhubung -> flutter devices
6. Jalankan aplikasi -> flutter run





