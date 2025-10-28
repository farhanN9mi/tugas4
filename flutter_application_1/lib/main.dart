import 'package:flutter/material.dart';
import 'dart:math';

// --- Model Data yang Lebih Lengkap ---
enum KategoriFeedback { uiux, performa, fitur, lainLain }

class FeedbackData {
  final String nama;
  final String email;
  final KategoriFeedback kategori;
  final String komentar;
  final int rating;
  final DateTime tanggal;
  final String idTiket;

  FeedbackData({
    required this.nama,
    required this.email,
    required this.kategori,
    required this.komentar,
    required this.rating,
    required this.tanggal,
    required this.idTiket,
  });
}

// --- Titik Masuk Aplikasi ---
void main() {
  runApp(const FormFeedbackApp());
}

class FormFeedbackApp extends StatelessWidget {
  const FormFeedbackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Feedback & Review App',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.grey[50],
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: const WelcomeScreen(), // Mulai dari halaman selamat datang
    );
  }
}

// --- HALAMAN 1: WELCOME SCREEN ---
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.rate_review, color: Colors.deepPurple, size: 100),
              const SizedBox(height: 24),
              const Text(
                'Selamat Datang di Aplikasi Feedback',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Bantu kami menjadi lebih baik dengan memberikan ulasan, kritik, dan saran Anda.',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                icon: const Icon(Icons.edit_note),
                label: const Text('Mulai Isi Formulir'),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const FeedbackStepperScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- HALAMAN 2: FORMULIR DENGAN STEPPER ---
class FeedbackStepperScreen extends StatefulWidget {
  const FeedbackStepperScreen({super.key});

  @override
  State<FeedbackStepperScreen> createState() => _FeedbackStepperScreenState();
}

class _FeedbackStepperScreenState extends State<FeedbackStepperScreen> {
  int _currentStep = 0;
  final _formKeys = [GlobalKey<FormState>(), GlobalKey<FormState>(), GlobalKey<FormState>()];

  // Data
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  KategoriFeedback _selectedKategori = KategoriFeedback.uiux;
  final _komentarController = TextEditingController();
  int _rating = 3;

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _komentarController.dispose();
    super.dispose();
  }

  void _kirimFeedback() {
    final feedbackData = FeedbackData(
      nama: _namaController.text,
      email: _emailController.text,
      kategori: _selectedKategori,
      komentar: _komentarController.text,
      rating: _rating,
      tanggal: DateTime.now(),
      idTiket: 'FB-${Random().nextInt(900000) + 100000}',
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => ThankYouScreen(feedback: feedbackData)),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Formulir Feedback'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stepper(
        type: StepperType.horizontal,
        currentStep: _currentStep,
        onStepContinue: () {
          bool isLastStep = _currentStep == getSteps().length - 1;
          if (_formKeys[_currentStep].currentState!.validate()) {
            if (isLastStep) {
              _kirimFeedback();
            } else {
              setState(() => _currentStep += 1);
            }
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() => _currentStep -= 1);
          }
        },
        controlsBuilder: (context, details) {
          bool isLastStep = _currentStep == getSteps().length - 1;
          return Padding(
            padding: const EdgeInsets.only(top: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (_currentStep > 0)
                  TextButton(
                    onPressed: details.onStepCancel,
                    child: const Text('Kembali'),
                  ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: details.onStepContinue,
                  child: Text(isLastStep ? 'Kirim' : 'Lanjut'),
                ),
              ],
            ),
          );
        },
        steps: getSteps(),
      ),
    );
  }

  List<Step> getSteps() => [
    Step(
      isActive: _currentStep >= 0,
      title: const Text('Info'),
      content: Form(
        key: _formKeys[0],
        child: Column(
          children: [
            TextFormField(
              controller: _namaController,
              decoration: const InputDecoration(labelText: 'Nama Anda', prefixIcon: Icon(Icons.person)),
              validator: (val) => val!.trim().isEmpty ? 'Nama tidak boleh kosong' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email Anda', prefixIcon: Icon(Icons.email)),
              keyboardType: TextInputType.emailAddress,
              validator: (val) => val!.isEmpty || !val.contains('@') ? 'Masukkan email yang valid' : null,
            ),
          ],
        ),
      ),
    ),
    Step(
      isActive: _currentStep >= 1,
      title: const Text('Ulasan'),
      content: Form(
        key: _formKeys[1],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Kategori Feedback:'),
            DropdownButtonFormField<KategoriFeedback>(
              value: _selectedKategori,
              items: KategoriFeedback.values.map((kategori) {
                String text;
                switch (kategori) {
                  case KategoriFeedback.uiux: text = 'Tampilan & Pengalaman (UI/UX)'; break;
                  case KategoriFeedback.performa: text = 'Performa & Kecepatan'; break;
                  case KategoriFeedback.fitur: text = 'Saran Fitur Baru'; break;
                  case KategoriFeedback.lainLain: text = 'Lain-lain'; break;
                }
                return DropdownMenuItem(value: kategori, child: Text(text));
              }).toList(),
              onChanged: (val) => setState(() => _selectedKategori = val!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _komentarController,
              decoration: const InputDecoration(labelText: 'Tuliskan komentar Anda di sini...'),
              maxLines: 5,
              validator: (val) => val!.trim().length < 10 ? 'Komentar minimal 10 karakter' : null,
            ),
          ],
        ),
      ),
    ),
    Step(
      isActive: _currentStep >= 2,
      title: const Text('Rating'),
      content: Form(
        key: _formKeys[2],
        child: Column(
          children: [
            const Text(
              'Secara keseluruhan, seberapa puas Anda dengan layanan kami?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _rating ? Icons.star_rounded : Icons.star_border_rounded,
                    color: Colors.amber,
                    size: 45,
                  ),
                  onPressed: () => setState(() => _rating = index + 1),
                );
              }),
            ),
            if (_rating < 3)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'Kami mohon maaf atas pengalaman Anda. Masukan Anda sangat berharga bagi kami.',
                  style: TextStyle(color: Colors.red[700]),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    ),
  ];
}

// --- HALAMAN 3: HALAMAN TERIMA KASIH ---
class ThankYouScreen extends StatelessWidget {
  final FeedbackData feedback;
  const ThankYouScreen({super.key, required this.feedback});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Proses Selesai'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 80),
              const SizedBox(height: 16),
              Text(
                'Terima Kasih, ${feedback.nama}!',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Feedback Anda telah berhasil dikirim dan akan segera kami proses.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Ringkasan Feedback Anda:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const Divider(),
                    _buildSummaryRow('Nomor Tiket:', feedback.idTiket),
                    _buildSummaryRow('Tanggal:', '${feedback.tanggal.toLocal()}'.split(' ')[0]),
                    _buildSummaryRow('Kategori:', feedback.kategori.toString().split('.').last),
                    _buildSummaryRow('Rating:', List.generate(feedback.rating, (index) => '⭐').join()),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                        (route) => false,
                  );
                },
                child: const Text('Kembali ke Halaman Awal'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.black54)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}