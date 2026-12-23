# Jam Pasir 60 Detik

Penghitung waktu 60 detik berbentuk jam pasir.

## Dua Angka

- **Angka atas:** sisa waktu, berkurang dari 60 ke 0.
- **Angka bawah:** waktu yang sudah berjalan, bertambah dari 0 ke 60.

Jumlah keduanya selalu 60. Saat angka atas mencapai 0, status menjadi **Selesai**.

## Tiga Tombol

- **Mulai:** menjalankan hitungan. Hanya bisa ditekan saat status **Siap**.
- **Reverse:** membalik jam pasir. Angka atas dan bawah bertukar, lalu hitungan langsung berjalan. Contoh: 40/20 menjadi 20/40.
- **Undo:** mengulang dari awal. Angka kembali ke 60/0 dan status menjadi **Siap**.

Reverse dan Undo baru aktif setelah Mulai ditekan.

**Catatan:** jika Reverse ditekan saat angka atas masih 60, hitungan langsung **Selesai**.
