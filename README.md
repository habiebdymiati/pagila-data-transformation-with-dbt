# Transformasi Data Pagila dengan dbt

Proyek dbt yang mengubah data transaksional toko rental DVD (Pagila, basis data contoh PostgreSQL) menjadi tabel dimensi, fakta, dan mart yang siap dianalisis, lengkap dengan snapshot riwayat perubahan dan uji kualitas data.

Proyek ini dikerjakan sebagai tugas kelas Data Engineer. Soal aslinya ada di [ASSIGNMENT.md](ASSIGNMENT.md).

## Masalah yang diselesaikan

Data Pagila tersimpan di 12 tabel transaksional: pelanggan, rental, pembayaran, film, kategori, inventori, toko, dan seterusnya. Pertanyaan bisnis yang sederhana butuh banyak join yang ditulis berulang:

- berapa nilai tiap pelanggan sepanjang waktu?
- berapa pendapatan harian tiap toko?
- film mana yang paling sering disewa dan paling besar pendapatannya?

Proyek ini memindahkan logika join dan perhitungan itu ke model dbt berlapis, sehingga pengguna cukup membaca satu tabel mart per pertanyaan.

## Alur transformasi

```
sumber Pagila (schema public, 12 tabel)
        |
        v
staging        6 view   pembersihan nama kolom dan tipe data
        |
        v
intermediate   3 tabel  dim_customers, dim_films, fact_payments
        |
        v
marts          3 tabel  satu tabel per pertanyaan bisnis
```

Di samping alur itu ada satu seed (`rating_descriptions`) dan dua snapshot (`snap_customers`, `snap_films`).

![Lineage graph](Lienage%20Graph.png)

## Model

### Staging (view)

| Model | Sumber | Yang dilakukan |
|---|---|---|
| `stg_customers` | `customer` | `activebool` menjadi `is_active`, `create_date` menjadi `created_at` |
| `stg_rentals` | `rental` | `rental_date` menjadi `rented_at`, `return_date` menjadi `returned_at` |
| `stg_payments` | `payment` | `payment_date` menjadi `paid_at` |
| `stg_films` | `film` | `length` menjadi `length_minutes`, `rating` diubah dari enum ke teks |
| `stg_inventory` | `inventory` | Memilih kolom kunci inventori, film, dan toko |
| `stg_stores` | `store` | Memilih kolom kunci toko, manajer, dan alamat |

### Intermediate (tabel)

| Model | Butir data | Isi |
|---|---|---|
| `dim_customers` | Satu baris per pelanggan | Nama lengkap, jumlah rental, rental pertama dan terakhir, total pembayaran |
| `dim_films` | Satu baris per film | Kategori, rating beserta deskripsinya (dari seed), jumlah inventori, jumlah disewa, penanda `is_available` |
| `fact_payments` | Satu baris per pembayaran | Pelanggan, staf, toko, film, tanggal bayar, dan jumlah |

### Marts (tabel)

| Model | Butir data | Menjawab |
|---|---|---|
| `mart_customer_performance` | Satu baris per pelanggan | Total rental, total pembayaran, dan rata-rata nilai pembayaran per rental |
| `mart_daily_revenue` | Satu baris per tanggal dan toko | Jumlah pembayaran, pelanggan unik, dan total pendapatan |
| `mart_film_performance` | Satu baris per film | Tarif sewa, jumlah inventori, jumlah disewa, dan total pendapatan |

### Seed, snapshot, dan macro

- **Seed** `rating_descriptions`: lima kode rating film (G, PG, PG-13, R, NC-17) beserta kepanjangannya.
- **Snapshot** `snap_customers`: mencatat riwayat bila nama pelanggan berubah.
- **Snapshot** `snap_films`: mencatat riwayat bila judul, tarif sewa, rating, atau deskripsi film berubah.
- **Macro** `full_name(first, last)`: menggabungkan nama depan dan belakang, supaya rumusnya tidak ditulis ulang di tiap model.

Kedua snapshot memakai strategi `check`: pada tiap run, dbt membandingkan nilai kolom yang dipantau dan menyimpan versi baru bila ada yang berubah.

## Uji kualitas data

Ada 29 uji: 27 uji bawaan dbt yang ditulis di berkas YAML tiap model, dan 2 uji SQL buatan sendiri di folder `tests/`.

| Jenis | Jumlah | Yang dijaga |
|---|---|---|
| `not_null` | 12 | Kunci dan nilai penting tidak boleh kosong |
| `unique` | 10 | Kunci tiap model tidak boleh ganda |
| `relationships` | 4 | Kunci di mart dan staging harus ada di tabel rujukannya |
| `accepted_values` | 1 | `rating` hanya boleh berisi lima kode yang dikenal |
| Uji rekonsiliasi | 2 | Total di mart harus sama dengan total di sumber |

Dua uji rekonsiliasi:

- `assert_customer_performance_matches_rentals`: jumlah rental dan total pembayaran di `mart_customer_performance` harus sama dengan `stg_rentals` dan `stg_payments`.
- `assert_daily_revenue_matches_payments`: jumlah pembayaran dan total pendapatan di `mart_daily_revenue` harus sama dengan `stg_payments`.

Uji jenis ini menangkap kesalahan yang lolos dari uji kunci, misalnya join yang menggandakan baris atau menghilangkan pembayaran.

## Hasil

`dbt run` membangun 12 model tanpa galat, dan `dbt test` meluluskan seluruh 29 uji.

| Model | Baris |
|---|---|
| `dim_customers` | 999 |
| `dim_films` | 1.000 |
| `fact_payments` | 51.061 |
| `mart_customer_performance` | 999 |
| `mart_daily_revenue` | 3.238 |
| `mart_film_performance` | 1.000 |

![Hasil dbt run](dbt%20run.png)

![Hasil dbt test](dbt%20test%202.png)

## Teknologi

| Peran | Alat |
|---|---|
| Transformasi | dbt 1.12 dengan adapter PostgreSQL |
| Basis data | PostgreSQL berisi Pagila |
| Lingkungan | Docker |

## Isi repositori

| Path | Isi |
|---|---|
| `models/staging/` | Enam view staging, deklarasi sumber, dan uji tiap model |
| `models/intermediate/` | Dimensi dan fakta |
| `models/marts/` | Tiga mart |
| `snapshots/` | Dua snapshot |
| `seeds/` | `rating_descriptions.csv` |
| `macros/` | Macro `full_name` |
| `tests/` | Dua uji rekonsiliasi |
| `dbt_project.yml` | Konfigurasi proyek |
| `ASSIGNMENT.md` | Soal tugas asli |

## Cara menjalankan

Repositori ini hanya berisi folder proyek dbt. PostgreSQL berisi Pagila dan berkas `profiles.yml` disediakan oleh lingkungan Docker kelas, yang tidak ikut disertakan di sini. Untuk menjalankannya di lingkungan sendiri, siapkan:

- PostgreSQL dengan data Pagila di schema `public`;
- profil dbt bernama `dbt_class` yang mengarah ke basis data itu.

Lalu jalankan dari folder proyek:

```bash
dbt debug       # memeriksa koneksi
dbt seed        # memuat rating_descriptions
dbt run         # membangun staging, intermediate, dan marts
dbt snapshot    # mengisi snap_customers dan snap_films
dbt test        # menjalankan 29 uji
```

Model dibangun di schema `dev_assignment`.

## Yang dipelajari

- Memisahkan pembersihan (staging) dari logika bisnis (intermediate dan marts) membuat tiap perubahan aturan cukup dilakukan di satu tempat.
- Uji kunci saja tidak cukup. Uji rekonsiliasi terhadap sumber diperlukan untuk memastikan join tidak mengubah total.
- Snapshot menyimpan riwayat perubahan data induk tanpa mengubah tabel sumbernya.
