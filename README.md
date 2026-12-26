# Katalog Gim (`katalog-gim-v3`)

Aplikasi iOS katalog video game berbasis **SwiftUI** yang terhubung ke [RAWG Video Games Database API](https://rawg.io/apidocs). Project ini dibangun dengan **Clean Architecture (3 Layer: Presentation, Domain, Data)**, **MVVM**, **Dependency Injection (Cleanse)**, **Reactive Programming (RxSwift)**, **Alamofire**, dan **Core Data / UserDefaults** sebagai bagian dari pengembangan menuju kriteria **iOS Developer Expert**.

---

## Fitur-Fitur Utama

1. **Beranda (Katalog Game)**
   - Menampilkan daftar game dari RAWG API (`page_size = 20`) dengan kartu informasi judul, tanggal rilis terformat lokal (`id_ID`), rating bintang, dan badge skor Metacritic.
   - Pencarian game secara real-time menggunakan `RxSwift` dengan `distinctUntilChanged` dan `debounce` 450 ms, serta pembatalan request otomatis (`SerialDisposable`).
   - Membedakan status *belum pernah memuat data* dengan *hasil pencarian kosong* sehingga state pencarian tetap terjaga saat berpindah tab.
   - Mendukung *pull-to-refresh*, *shimmer skeleton loading*, *empty state*, dan *error state* dengan tombol **Coba Lagi**.

2. **Detail Game**
   - Menampilkan gambar sampul game, judul, ringkasan rating (`★ / 5.0`), jumlah ulasan, dan skor Metacritic.
   - Kartu metadata terstruktur: tanggal rilis, estimasi waktu bermain, genre, platform, developer, publisher, dan website.
   - Deskripsi lengkap game serta tombol **Favorit** (ikon hati) di navigation bar dengan *haptic feedback*.

3. **Favorit (Core Data)**
   - Menyimpan dan menghapus game favorit secara lokal menggunakan **Core Data** (`KatalogModel`).
   - Sinkronisasi daftar favorit secara reaktif antar layar menggunakan `PublishSubject` + `flatMapLatest` RxSwift.
   - Mendukung aksi *swipe-to-delete* dan menampilkan *empty state* saat belum ada game favorit.

4. **About & Edit Profil (Data Persistence)**
   - Menampilkan profil pengembang dengan data default bawaan (`Amran` — `iOS Developer`).
   - Halaman **Edit Profil** untuk mengubah nama lengkap, peran/jabatan, bio singkat, serta memilih foto profil kustom dari galeri (`PhotosPicker`).
   - Mendukung tombol **Reset ke Data Default** dan propagasi error penyimpanan lokal (`UserDefaults` & `FileManager`) ke UI lewat alert.

---

## Desain Mockup

Referensi wireframe seluruh layar tersedia di folder [`mockup/`](mockup):

| Layar | File Mockup |
| --- | --- |
| Beranda | [beranda_screen.jpg](mockup/beranda_screen.jpg) |
| Detail Game | [detail_screen.jpg](mockup/detail_screen.jpg) |
| Favorit (Terisi) | [favorite_screen.jpg](mockup/favorite_screen.jpg) |
| Favorit (Kosong) | [favorite_empty_screen.jpg](mockup/favorite_empty_screen.jpg) |
| About / Profil | [about_screen.jpg](mockup/about_screen.jpg) |
| Edit Profil | [edit_profile_screen.jpg](mockup/edit_profile_screen.jpg) |

---

## Tech Stack

| Kategori | Teknologi / Library |
| --- | --- |
| **Bahasa & UI** | Swift 5, SwiftUI (`TabView`, `NavigationStack`, `@Observable`, `PhotosUI`) |
| **Arsitektur** | Clean Architecture (Presentation, Domain, Data) + MVVM |
| **Dependency Injection** | [Cleanse](https://github.com/square/Cleanse) (`4.2.6`) — `RootComponent`, `Module`, `AssistedFactory` |
| **Reactive Programming** | [RxSwift](https://github.com/ReactiveX/RxSwift) (`6.10.2`) — `Observable`, `PublishSubject`, `SerialDisposable`, `DisposeBag` |
| **Networking** | [Alamofire](https://github.com/Alamofire/Alamofire) (`5.12.2`) + RAWG API |
| **Persistence & Cache** | Core Data (Favorit), `UserDefaults` + `FileManager` (Profil), `NSCache` via `ImageDataCaching` (Gambar) |
| **Linter** | [SwiftLint](https://github.com/realm/SwiftLint) dengan aturan ketat pada [`.swiftlint.yml`](.swiftlint.yml) |

---

## Arsitektur & Struktur Project

Project menerapkan **Dependency Rule** Clean Architecture:
- **Domain Layer** hanya bergantung pada `Foundation` dan `RxSwift`, serta tidak mengakses Data Layer maupun Presentation Layer.
- **Data Layer** mengisolasi seluruh DTO response JSON dan Core Data `NSManagedObject`, lalu memetakannya ke Domain Model melalui `GameMapper`.
- **Presentation Layer** hanya mengonsumsi Domain Model dan menerima dependensi yang sudah di-resolve oleh **Cleanse** dari *Composition Root* (`KatalogGimApp`) sebelum UI dan logic dijalankan.

```text
katalog-gim-v3/
├── App/
│   ├── KatalogGimApp.swift            # Composition Root (@main)
│   └── DI/                            # Cleanse AppComponent & Modules (Data, Domain, Presentation)
├── Domain/
│   ├── Model/                         # GameModel, GameDetailModel, UserProfileModel, DomainError
│   ├── Repository/                    # Repository Protocols
│   └── UseCase/                       # UseCase Protocols & Interactors
├── Data/
│   ├── Config/                        # APIConfig (RAWG baseURL & API Key)
│   ├── Remote/                        # RAWGRemoteDataSource, ImageRemoteDataSource, Response DTOs
│   ├── Local/                         # CoreDataStack, FavoriteGameEntity, Favorite & Profile LocalDataSource
│   ├── Mapper/                        # GameMapper (DTO / Core Data Entity <-> Domain Model)
│   └── Repository/                    # Implementasi GameRepository, ProfileRepository, ImageRepository
└── Presentation/
    ├── Helpers/                       # DateFormatterHelper, PresentationImageLoader
    ├── ViewModels/                    # HomeViewModel, FavoritesViewModel, GameDetailViewModel, AboutViewModel
    └── Views/                         # MainTabView, Screens/, Components/
```

---

## Cara Menjalankan Project

### Prasyarat
- macOS dengan **Xcode** (iOS Simulator iOS 17.0+)
- Koneksi internet untuk resolusi Swift Package Manager (`Alamofire`, `Cleanse`, `RxSwift`) dan pengambilan data dari RAWG API
- *(Opsional)* **SwiftLint** (`brew install swiftlint`) untuk pengecekan style kode

### Langkah Setup
1. **Clone repository** dan buka project Xcode:
   ```bash
   open katalog-gim-v3.xcodeproj
   ```
2. **Konfigurasi API Key RAWG** (opsional jika ingin menggunakan API key pribadi):
   - Dapatkan API key gratis dari [rawg.io/apidocs](https://rawg.io/apidocs).
   - Ubah nilai `apiKey` pada [`katalog-gim-v3/Data/Config/APIConfig.swift`](katalog-gim-v3/Data/Config/APIConfig.swift).
3. **Tunggu Swift Package Manager** menyelesaikan unduhan dependency (`Alamofire`, `Cleanse`, `RxSwift`), lalu pilih Simulator iOS dan tekan **Run (`Cmd + R`)**.

### Verifikasi Build & Lint via CLI
```bash
# Cek aturan SwiftLint
swiftlint lint

# Build project lewat command line
xcodebuild build \
  -project katalog-gim-v3.xcodeproj \
  -scheme katalog-gim-v3 \
  -configuration Debug \
  -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator'
```
