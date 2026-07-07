# Modul Pertemuan 13: Pengujian (Testing) pada Flutter

> **Kode Sumber (Source Code):**
> Anda dapat mengunduh atau melihat keseluruhan kode proyek dari modul ini melalui repositori GitHub berikut:
> 👉 [https://github.com/bamscodes/unit-widget-testing](https://github.com/bamscodes/unit-widget-testing)

Pada modul pertemuan ini, kita akan belajar mengenai konsep **Testing** pada Flutter. Terdapat tiga jenis pengujian utama dalam pengembangan aplikasi Flutter:

1. **Unit Testing**: Proses pengujian bagian terkecil dari sebuah perangkat lunak (biasanya fungsi, metode, atau *class*) untuk memastikan bahwa bagian logika tersebut berfungsi dengan benar secara independen.
2. **Widget Testing (Component Testing)**: Proses pengujian pada tingkat antarmuka pengguna (UI). Pengujian ini memastikan bahwa suatu widget (misalnya tombol, teks, atau halaman) dirender dengan benar, serta dapat berinteraksi sesuai harapan ketika menerima aksi dari pengguna (seperti ditekan, diketik, atau digeser).
3. **Integration Testing**: Proses pengujian keseluruhan sistem aplikasi secara *end-to-end*. Pengujian ini memastikan semua komponen (UI, logika bisnis, database, koneksi API) saling terintegrasi dan bekerja sama dengan baik seperti saat digunakan oleh pengguna nyata pada emulator atau perangkat fisik.

## Mengapa Kita Perlu Melakukan Testing?

- **Mendeteksi Bug Lebih Awal**: Menemukan dan memperbaiki kesalahan sejak fase penulisan kode, jauh sebelum aplikasi dirilis ke tangan pengguna.
- **Mencegah Regresi (Regression)**: Menambahkan fitur baru atau mengubah kode lama terkadang merusak fitur lain yang tadinya sudah berjalan baik. Testing otomatis dapat mencegah hal ini terjadi tanpa sepengetahuan kita.
- **Refactoring yang Aman**: Developer bisa merombak struktur atau merapikan kode dengan rasa aman dan percaya diri. Selama semua *test* masih lulus (*Passed*), berarti perubahan tersebut tidak merusak cara kerja aplikasi.
- **Living Documentation**: Kode *test* sering kali menjadi dokumentasi yang sangat baik untuk menunjukkan contoh cara pemakaian suatu fungsi atau komponen.
- **Menghemat Waktu dan Tenaga**: Automasi testing menghemat waktu yang biasa dihabiskan untuk *manual testing* berulang kali di setiap rilis atau perubahan fitur.

Pada modul ini, kita akan fokus dan menggunakan contoh aplikasi *Counter* sederhana. Namun, tidak seperti kode standar Flutter pada umumnya, di sini struktur kodenya akan kita pisahkan (tidak ditumpuk dalam 1 file) agar memenuhi prinsip *Separation of Concerns*. Pemisahan ini membuat kode logika utama (controller) benar-benar terpisah dari tampilan (UI), sehingga sangat mudah untuk diuji secara independen tanpa bergantung pada *widget tree*.

## Persiapan: Membuat Proyek Aplikasi

Sebelum mulai menulis kode, pastikan Anda telah menyiapkan kerangka aplikasi terlebih dahulu dengan langkah-langkah berikut:

1. **Membuat Proyek Baru:** Buka terminal dan jalankan perintah untuk membuat proyek Flutter baru:
   ```bash
   flutter create unit_widget_testing
   ```
2. **Masuk ke Direktori Proyek:** Arahkan terminal ke dalam folder proyek tersebut:
   ```bash
   cd unit_widget_testing
   ```
3. **Memastikan Dependency Testing:** Buka file `pubspec.yaml` dan pastikan package `flutter_test` sudah tersedia di bagian `dev_dependencies` (biasanya sudah otomatis disertakan oleh Flutter):
   ```yaml
   dev_dependencies:
     flutter_test:
       sdk: flutter
   ```

Setelah persiapan di atas selesai, Anda dapat mulai menambahkan dan memodifikasi file. Berikut adalah seluruh kode aplikasi kita beserta penjelasannya secara rinci, dipecah menjadi 5 file terpisah.

---

## 1. Logika Bisnis (Controller)
**File:** `lib/counter_controller.dart`

File ini berisi logika hitungan utama dari aplikasi. Tidak ada kode UI (seperti *Widget*) di dalam file ini, hanya murni menggunakan kode Dart dasar. Hal ini adalah kunci yang memudahkan kita untuk melakukan *unit testing*.

```dart
class CounterController {
  // Variabel private (hanya bisa diakses di dalam class ini) untuk menyimpan nilai counter.
  int _counter = 0;

  // Getter (pengambil nilai) untuk membaca nilai _counter dari luar class secara aman.
  int get counter => _counter;

  // Fungsi untuk menambah nilai counter sebesar 1.
  void increment() {
    _counter++;
  }

  // Fungsi untuk mengurangi nilai counter sebesar 1.
  // Logika di sini mencegah nilai menjadi kurang dari 0 (negatif).
  void decrement() {
    if (_counter > 0) {
      _counter--;
    }
  }
  
  // Fungsi untuk mengembalikan nilai counter ke 0.
  void reset() {
    _counter = 0;
  }
}
```

**Penjelasan Kode:**
- `int _counter = 0;`: Ini adalah deklarasi properti *private* dengan nilai awal 0. Penggunaan garis bawah (`_`) di awal nama variabel menandakan bahwa properti ini hanya bersifat lokal pada class dan tidak bisa diubah langsung dari luar (enkapsulasi).
- `int get counter => _counter;`: Ini disebut dengan fungsi `getter`. Ia menyediakan akses baca (*read-only*) bagi kelas lain (seperti UI) ke variabel `_counter`.
- `increment()`, `decrement()`, dan `reset()`: Merupakan metode-metode *action* yang mengubah nilai dari *state* (`_counter`). Logika pada fungsi `decrement()` menjamin nilai tidak bisa turun di bawah nol, yang mana ini adalah kondisi ideal untuk kita ujikan di Unit Test.

---

## 2. Pengujian Kode (Unit Test)
**File:** `test/counter_controller_test.dart`

Ini adalah inti pembelajaran modul ini. Di file inilah kita menulis serangkaian skenario kode otomatis untuk "menguji" `CounterController` yang sudah kita buat pada langkah pertama.

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:unit_widget_testing/counter_controller.dart';

void main() {
  // group() digunakan untuk mengelompokkan beberapa tes yang berhubungan dalam 1 kategori.
  group('CounterController', () {
    late CounterController controller;

    // setUp() dijalankan secara otomatis SEBELUM setiap fungsi test() di dalam grup ini dieksekusi.
    // Tujuannya agar setiap tes selalu mendapatkan kondisi awal yang baru (instance baru yang bersih).
    setUp(() {
      controller = CounterController();
    });

    // test() mendefinisikan satu skenario pengujian spesifik secara tunggal.
    test('initial value should be 0', () {
      // expect() membandingkan nilai aktual dengan nilai yang diharapkan.
      // Di sini kita mengharapkan nilai awal counter (aktual) adalah 0 (harapan).
      expect(controller.counter, 0);
    });

    test('increment should increase counter by 1', () {
      // Menjalankan aksi uji coba: panggil fungsi increment
      controller.increment();
      // Memeriksa hasilnya
      expect(controller.counter, 1);
      
      controller.increment();
      expect(controller.counter, 2);
    });

    test('decrement should decrease counter by 1', () {
      controller.increment(); // Menaikkan menjadi 1
      controller.increment(); // Menaikkan menjadi 2
      controller.decrement(); // Mengurangi menjadi 1
      expect(controller.counter, 1); // Hasil harus 1
    });

    test('decrement should not go below 0', () {
      controller.decrement(); // Sengaja dikurangi padahal nilai masih 0
      expect(controller.counter, 0); // Hasilnya tetap 0, karena logika decrement() kita mencegah minus
    });

    test('reset should set counter to 0', () {
      controller.increment();
      controller.increment(); // Nilai sekarang menjadi 2
      controller.reset();     // Menjalankan reset
      expect(controller.counter, 0); // Harus kembali ke 0
    });
  });
}
```

**Penjelasan Kode Testing:**
- `group(...)`: Membantu mengatur struktur pengujian dan pelaporan di terminal menjadi lebih rapi dan jelas konteksnya.
- `setUp(...)`: Memastikan state yang digunakan pada tiap fungsi `test` selalu bersih. Tanpa `setUp`, nilai pada tes kedua bisa saja terpengaruh oleh operasi nilai yang diubah di tes pertama (karena instance obyek tidak dihancurkan).
- `test(...)`: Tempat di mana kita menuliskan langkah skenario. Biasa mengikuti pola *Arrange* (persiapan), *Act* (aksi kode kita), dan *Assert* (pemeriksaan hasil).
- `expect(actual, matcher)`: Ini adalah bagian utama pengujian (Assert). Fungsi bawaan Flutter Test ini akan membandingkan `actual` (hasil riil dari fungsi kita) dengan `matcher` (nilai harapan). Jika tidak cocok, tes akan otomatis dinyatakan **Gagal (*Failed*)**.

---

## 3. Tampilan Aplikasi (View / UI)
**File:** `lib/counter_view.dart`

File ini bertanggung jawab hanya pada elemen visual (layout/tata letak) menggunakan *Flutter Framework*. File ini sama sekali tidak memiliki logika cara menghitung nilai. Ia bergantung pada `CounterController` untuk memproses data.

```dart
import 'package:flutter/material.dart';
import 'counter_controller.dart';

class CounterView extends StatefulWidget {
  const CounterView({super.key});

  @override
  State<CounterView> createState() => _CounterViewState();
}

class _CounterViewState extends State<CounterView> {
  // Membuat instance (obyek) dari controller yang sudah kita buat.
  final CounterController _controller = CounterController();

  // Fungsi pembantu (helper) untuk memanggil controller sekaligus memperbarui UI
  void _incrementCounter() {
    setState(() {
      _controller.increment();
    });
  }

  void _decrementCounter() {
    setState(() {
      _controller.decrement();
    });
  }

  void _resetCounter() {
    setState(() {
      _controller.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Flutter Unit Test Demo'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'You have pushed the button this many times:',
            ),
            // Menampilkan nilai hitungan ke layar
            Text(
              '${_controller.counter}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            // Deretan tombol interaksi aksi pengguna (Min, Refresh, Plus)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _decrementCounter,
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: _resetCounter,
                  child: const Icon(Icons.refresh),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: _incrementCounter,
                  child: const Icon(Icons.add),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
```

**Penjelasan Kode UI:**
- Menggunakan widget `StatefulWidget` karena tampilan aplikasi akan berubah-ubah merespon tindakan menekan tombol.
- `setState(...)`: Merupakan fungsi standar Flutter untuk memberi tahu *framework* agar segera membangun/menggambar ulang (merender) bagian tampilan (layout) karena telah terjadi perubahan nilai pada State yang sedang aktif.
- Antarmuka (UI) dirender menggunakan komponen bawaan Material Flutter seperti `Scaffold`, `Text`, `Row`, `Column`, dan kumpulan `ElevatedButton`.
- Kode pemanggil aksi disisipkan pada atribut `onPressed` di tiap-tiap tombol untuk dieksekusi saat tombol disentuh.

---

## 4. Konfigurasi Dasar Aplikasi (App)
**File:** `lib/app.dart`

File ini mengatur pondasi dan kerangka aplikasi berupa *widget* `MaterialApp`.

```dart
import 'package:flutter/material.dart';
import 'counter_view.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unit Test Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // Menjadikan CounterView sebagai halaman yang dimuat pertama kali
      home: const CounterView(),
    );
  }
}
```

**Penjelasan Kode App:**
- `MaterialApp` merupakan pintu gerbang yang memberikan aplikasi akses ke dalam standar *Material Design* seperti dukungan navigasi rute, palet tema warna keseluruhan (ThemeData), dan manajemen tampilan.
- Pada atribut `home`, kita mengisi halaman `CounterView` sehingga halaman tersebut yang akan muncul saat pengguna baru membuka aplikasinya.

---

## 5. Titik Masuk (Entry Point)
**File:** `lib/main.dart`

Sistem *Flutter* / *Dart* membutuhkan satu titik awal mutlak untuk mengeksekusi semua program yang ada.

```dart
import 'package:flutter/material.dart';
import 'app.dart';

void main() {
  // Menjalankan aplikasi secara utuh dengan memanggil root class MyApp()
  runApp(const MyApp());
}
```

**Penjelasan Entry Point:**
- Fungsi utama `void main()` hanyalah menjadi sebuah sakelar nyala untuk aplikasi. 
- Fungsi `runApp()` akan menerima parameter berupa *widget* utama (`MyApp`) dan menempelkannya (mount) langsung pada layar kosong sistem perangkat lunak perangkat yang sedang berjalan.
- Pemisahan (decoupling) isi `main.dart` dengan kerangka logika `app.dart` dianggap sebagai teknik *best practice* di Flutter. Karena akan sangat mempermudah proses automasi *testing widget* pada tingkatan kerangka `MyApp` itu sendiri di masa depan (misalnya pada Widget Test).

---

## 6. Pengujian Antarmuka (Widget Test)
**File:** `test/widget_test.dart`

Selain menguji logika secara terpisah (*Unit Test*), kita juga bisa menguji tampilan dan interaksi *Widget* seolah-olah sedang digunakan oleh pengguna (*Widget Test*). Pada pengujian ini, kita menyimulasikan sentuhan pada tombol *tambah*, *kurang*, dan *refresh*, kemudian memeriksa teks yang muncul di layar tanpa harus membuka emulator.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unit_widget_testing/app.dart';

void main() {
  testWidgets('Counter Widget Tests (Increment, Decrement, Reset)', (WidgetTester tester) async {
    // 1. Memuat aplikasi dan melakukan render pertama (pump)
    await tester.pumpWidget(const MyApp());

    // 2. Memastikan angka dimulai dari 0
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // 3. Menguji Penambahan (Increment)
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump(); // memicu render ulang (setState)
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);

    // 4. Menguji Pengurangan (Decrement)
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(find.text('1'), findsNothing);
    expect(find.text('0'), findsOneWidget);

    // Memastikan angka tidak minus saat nol dikurangi lagi
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(find.text('0'), findsOneWidget);

    // 5. Menguji Reset
    await tester.tap(find.byIcon(Icons.add));
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('2'), findsOneWidget); // Pastikan angka 2

    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pump();
    expect(find.text('2'), findsNothing);
    expect(find.text('0'), findsOneWidget); // Kembali ke 0
  });
}
```

**Penjelasan Widget Testing:**
- `testWidgets(...)`: Digunakan khusus untuk pengujian yang melibatkan *Widget*. Ia menyediakan objek `WidgetTester` (`tester`) untuk memanipulasi komponen antarmuka.
- `tester.pumpWidget(...)`: Sama seperti `runApp()`, ini memuat (*mount*) dan merender aplikasi untuk pertama kalinya ke dalam *virtual environment*.
- `find.byIcon(...)` dan `find.text(...)`: Berfungsi (seperti *query selector*) untuk mencari elemen-elemen di layar berdasarkan ikon yang dipakai atau teks yang terlihat.
- `tester.tap(...)`: Menyimulasikan interaksi fisik jari pengguna yang menyentuh/mengetuk tombol di layar.
- `tester.pump(...)`: **Sangat penting**. Fungsi ini wajib dipanggil setiap kali kita melakukan aksi yang mengubah UI (seperti mengetuk tombol). Ini menyimulasikan majunya *frame* animasi aplikasi agar perubahan UI akibat `setState()` dirender di memori pengujian.
- `findsOneWidget` dan `findsNothing`: *Matcher* (pencocok) khusus *Widget* yang memastikan bahwa elemen yang dicari benar-benar dirender tepat satu (ada di layar) atau tidak dirender sama sekali.

---

## Pengujian Keseluruhan

Masukkan perintah di bawah ini pada Terminal/Command Line untuk menjalankan keseluruhan pengujian secara bersamaan (baik *Unit Test* maupun *Widget Test*): 

```bash
flutter test
```

Perintah di atas akan mengeksekusi semua file *test* yang ada di dalam folder `test/`, dan membuktikan bahwa semua skenario (logika backend maupun interaksi layar) bisa lolos dengan status "*Passed*" hanya dalam kurun waktu beberapa detik saja.
