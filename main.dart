import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const ZClipApp());

const purple = Color(0xFF8065F6);
const backendUrl = String.fromEnvironment(
  'ZCLIP_API',
  defaultValue: 'http://10.0.2.2:8000',
);

class ZClipApp extends StatelessWidget {
  const ZClipApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZCLIP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF10111B),
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final urlController = TextEditingController();
  String duration = '60 detik';
  String subtitleStyle = 'Warna-warni';
  bool busy = false;
  String status = 'Masukkan link video untuk memulai.';
  List<dynamic> clips = [];

  bool validYouTubeUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasAuthority) return false;
    final host = uri.host.toLowerCase();
    return host == 'youtube.com' ||
        host.endsWith('.youtube.com') ||
        host == 'youtu.be' ||
        host.endsWith('.youtu.be');
  }

  Future<void> analyze() async {
    final url = urlController.text.trim();
    if (!validYouTubeUrl(url)) {
      setState(() => status = 'Masukkan URL YouTube yang valid.');
      return;
    }
    setState(() {
      busy = true;
      clips = [];
      status = 'Memeriksa link dan mengirim permintaan ke server...';
    });

    try {
      final response = await http
          .post(
            Uri.parse('$backendUrl/analyze-link'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'url': url,
              'clip_seconds': duration == '30 detik'
                  ? 30
                  : duration == '90 detik' ? 90 : 60,
              'subtitle_style': subtitleStyle,
            }),
          )
          .timeout(const Duration(seconds: 20));

      final data = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        setState(() {
          status = data['message'] ?? 'Permintaan diterima.';
          clips = data['clips'] ?? [];
        });
      } else {
        setState(() => status =
            data['detail'] ?? 'Server belum siap (${response.statusCode}).');
      }
    } catch (_) {
      setState(() => status =
          'Belum terhubung ke server ZCLIP. Jalankan backend terlebih dahulu.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> openYouTube() async {
    final uri = Uri.tryParse(urlController.text.trim());
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  void dispose() {
    urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.content_cut_rounded, color: purple),
            SizedBox(width: 9),
            Text('ZCLIP', style: TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Info',
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'ZCLIP',
              applicationVersion: '1.0.0',
              children: const [
                Text('AI video clipper starter. Pemrosesan video memerlukan backend.'),
              ],
            ),
            icon: const Icon(Icons.info_outline),
          )
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 8),
            const Text('Long video in.',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
            const Text('Viral clips out.',
                style: TextStyle(fontSize: 30, color: purple, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text('Ubah video panjang menjadi klip pendek dengan bantuan AI.',
                style: TextStyle(color: Colors.white.withOpacity(.65))),
            const SizedBox(height: 26),
            _sectionTitle('SUMBER VIDEO'),
            const SizedBox(height: 10),
            TextField(
              controller: urlController,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                hintText: 'Tempel link YouTube di sini',
                prefixIcon: const Icon(Icons.link),
                filled: true,
                fillColor: const Color(0xFF202236),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 9),
            OutlinedButton.icon(
              onPressed: openYouTube,
              icon: const Icon(Icons.open_in_new),
              label: const Text('Buka link YouTube'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Catatan: link bukan izin untuk mengunduh video. Gunakan file milik sendiri atau yang boleh kamu edit. Impor file video akan ditambahkan pada tahap berikutnya.',
              style: TextStyle(fontSize: 12, color: Colors.white60),
            ),
            const SizedBox(height: 24),
            _sectionTitle('PENGATURAN KLIP'),
            const SizedBox(height: 10),
            _dropdown('Durasi klip', duration,
                ['30 detik', '60 detik', '90 detik'],
                (v) => setState(() => duration = v!)),
            const SizedBox(height: 12),
            _dropdown('Gaya subtitle', subtitleStyle,
                ['Warna-warni', 'Putih minimalis', 'Kuning tebal'],
                (v) => setState(() => subtitleStyle = v!)),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: busy ? null : analyze,
              style: FilledButton.styleFrom(
                backgroundColor: purple,
                padding: const EdgeInsets.symmetric(vertical: 17),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
              ),
              icon: busy
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.auto_awesome),
              label: Text(busy ? 'MEMPROSES...' : 'ANALISIS DENGAN AI',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 20),
            _sectionTitle('STATUS PROYEK'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF202236),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: purple.withOpacity(.25)),
              ),
              child: Text(status, style: const TextStyle(height: 1.45)),
            ),
            if (clips.isNotEmpty) ...[
              const SizedBox(height: 20),
              _sectionTitle('HASIL KLIP'),
              ...clips.map((clip) => ListTile(
                    leading: const Icon(Icons.video_file, color: purple),
                    title: Text(clip['title'] ?? 'Klip'),
                    subtitle: Text('${clip['start']} - ${clip['end']}'),
                  )),
            ],
            const SizedBox(height: 28),
            Center(
              child: Text('ZCLIP • BUILT FOR CLIPPERS',
                  style: TextStyle(
                      color: Colors.white.withOpacity(.35),
                      letterSpacing: 1.2,
                      fontSize: 10)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String value) => Text(value,
      style: const TextStyle(
          fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.4,
          color: Color(0xFFB9ACFF)));

  Widget _dropdown(String label, String value, List<String> items,
      ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF202236),
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
            labelText: label, border: InputBorder.none),
        dropdownColor: const Color(0xFF202236),
        items: items.map((e) =>
            DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
      ),
    );
  }
}
