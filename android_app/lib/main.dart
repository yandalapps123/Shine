// SHINE Android — aplikasi Flutter yang memuat SHINE (Google Apps Script)
// Isi aplikasi selalu mengikuti deploy terbaru; APK hanya perlu dibuat ulang
// bila nama, ikon, atau alamat aplikasi berubah.

import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

/// Alamat SHINE yang dibuka aplikasi.
const String kStartUrl = 'https://yandalapps123.github.io/Shine/';

/// Domain yang tetap dibuka di dalam aplikasi. Selain ini dibuka di aplikasi lain
/// (WhatsApp, Google Maps, browser, telepon, dll).
const List<String> kInternalHosts = [
  'yandalapps123.github.io',
  'script.google.com',
  'script.googleusercontent.com',
  'googleusercontent.com',
  'accounts.google.com',
  'docs.google.com',
  'drive.google.com',
  'gstatic.com',
  'googleapis.com',
  'google.com',
  'supabase.co',
];

const Color kNavy = Color(0xFF0A3F97);
const Color kNavyDark = Color(0xFF072C6B);
const Color kYellow = Color(0xFFFACC15);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: kNavyDark,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  runApp(const ShineApp());
}

class ShineApp extends StatelessWidget {
  const ShineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SHINE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kNavy, primary: kNavy),
        useMaterial3: true,
      ),
      home: const ShineHome(),
    );
  }
}

class ShineHome extends StatefulWidget {
  const ShineHome({super.key});

  @override
  State<ShineHome> createState() => _ShineHomeState();
}

class _ShineHomeState extends State<ShineHome> {
  late final WebViewController _web;
  final ImagePicker _imagePicker = ImagePicker();

  int _progress = 0;
  bool _firstLoadDone = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
        onPageStarted: (_) {
          if (mounted) setState(() => _error = null);
        },
        onPageFinished: (_) {
          if (mounted) setState(() => _firstLoadDone = true);
        },
        onWebResourceError: (WebResourceError e) {
          if (e.isForMainFrame == false) return; // abaikan error gambar/iframe kecil
          if (mounted) setState(() => _error = e.description);
        },
        onNavigationRequest: _onNavigationRequest,
      ));

    final platform = _web.platform;
    if (platform is AndroidWebViewController) {
      platform.setMediaPlaybackRequiresUserGesture(false);
      platform.setOnShowFileSelector(_onShowFileSelector);
      platform.setGeolocationPermissionsPromptCallbacks(
        onShowPrompt: (GeolocationPermissionsRequestParams request) async {
          final status = await Permission.locationWhenInUse.request();
          return GeolocationPermissionsResponse(
            allow: status.isGranted,
            retain: status.isGranted,
          );
        },
      );
      // SHINE dari Apps Script berjalan di iframe Google: izinkan cookie pihak ketiga
      final cookies = WebViewCookieManager().platform;
      if (cookies is AndroidWebViewCookieManager) {
        cookies.setAcceptThirdPartyCookies(platform, true);
      }
    }

    _web.loadRequest(Uri.parse(kStartUrl));
  }

  // ---------- Navigasi: link luar dibuka di aplikasi lain ----------
  bool _isInternal(Uri uri) {
    final host = uri.host.toLowerCase();
    if (host.isEmpty) return true;
    if (host.startsWith('maps.') || uri.path.startsWith('/maps')) return false;
    return kInternalHosts.any((h) => host == h || host.endsWith('.$h'));
  }

  Future<NavigationDecision> _onNavigationRequest(NavigationRequest req) async {
    final uri = Uri.tryParse(req.url);
    if (uri == null) return NavigationDecision.navigate;
    const webSchemes = {'http', 'https', 'about', 'data', 'blob', 'javascript'};
    if (webSchemes.contains(uri.scheme)) {
      if (!req.isMainFrame || _isInternal(uri)) return NavigationDecision.navigate;
      await _openExternal(uri);
      return NavigationDecision.prevent;
    }
    // whatsapp:, tel:, mailto:, intent:, geo:, dll
    await _openExternal(uri, raw: req.url);
    return NavigationDecision.prevent;
  }

  Future<void> _openExternal(Uri uri, {String? raw}) async {
    try {
      if (uri.scheme == 'intent' && raw != null) {
        final m = RegExp(r'S\.browser_fallback_url=([^;]+)').firstMatch(raw);
        if (m != null) {
          uri = Uri.parse(Uri.decodeComponent(m.group(1)!));
        }
      }
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) _snack('Tidak ada aplikasi untuk membuka tautan ini');
    } catch (_) {
      _snack('Tautan tidak bisa dibuka');
    }
  }

  // ---------- Upload file / foto dari form ----------
  Future<List<String>> _onShowFileSelector(FileSelectorParams params) async {
    final accept = params.acceptTypes.join(',').toLowerCase();
    final imageOnly = accept.isNotEmpty &&
        accept.split(',').every((t) => t.trim().isEmpty || t.contains('image') ||
            RegExp(r'\.(jpe?g|png|webp|heic|gif)$').hasMatch(t.trim()));
    final multiple = params.mode == FileSelectorMode.openMultiple;

    try {
      if (imageOnly) {
        String? source = params.isCaptureEnabled ? 'camera' : await _askImageSource();
        if (source == null) return <String>[];
        if (source == 'camera') {
          final cam = await Permission.camera.request();
          if (!cam.isGranted) {
            _snack('Izin kamera ditolak');
            return <String>[];
          }
          final x = await _imagePicker.pickImage(
              source: ImageSource.camera, imageQuality: 85, maxWidth: 2560);
          return x == null ? <String>[] : [Uri.file(x.path).toString()];
        }
        if (multiple) {
          final xs = await _imagePicker.pickMultiImage(imageQuality: 85, maxWidth: 2560);
          return xs.map((x) => Uri.file(x.path).toString()).toList();
        }
        final x = await _imagePicker.pickImage(
            source: ImageSource.gallery, imageQuality: 85, maxWidth: 2560);
        return x == null ? <String>[] : [Uri.file(x.path).toString()];
      }

      final res = await FilePicker.platform.pickFiles(allowMultiple: multiple);
      if (res == null) return <String>[];
      return res.files
          .where((f) => f.path != null)
          .map((f) => Uri.file(f.path!).toString())
          .toList();
    } catch (e) {
      _snack('Gagal memilih file');
      return <String>[];
    }
  }

  Future<String?> _askImageSource() {
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined, color: kNavy),
            title: const Text('Ambil foto dengan kamera'),
            onTap: () => Navigator.pop(ctx, 'camera'),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined, color: kNavy),
            title: const Text('Pilih dari galeri'),
            onTap: () => Navigator.pop(ctx, 'gallery'),
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  // ---------- Tombol kembali ----------
  Future<void> _handleBack() async {
    if (await _web.canGoBack()) {
      await _web.goBack();
      return;
    }
    if (!mounted) return;
    final keluar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari SHINE?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Keluar')),
        ],
      ),
    );
    if (keluar == true) SystemNavigator.pop();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _retry() {
    setState(() {
      _error = null;
      _progress = 0;
    });
    _web.loadRequest(Uri.parse(kStartUrl));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Stack(children: [
            WebViewWidget(controller: _web),
            if (_firstLoadDone && _progress < 100 && _error == null)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(
                  value: _progress / 100,
                  minHeight: 3,
                  color: kYellow,
                  backgroundColor: Colors.transparent,
                ),
              ),
            if (!_firstLoadDone && _error == null) _Splash(progress: _progress),
            if (_error != null) _OfflineView(onRetry: _retry),
          ]),
        ),
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash({required this.progress});
  final int progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kNavyDark, kNavy, Color(0xFF1572D6)],
        ),
      ),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 168,
            height: 168,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 30, offset: const Offset(0, 12))],
            ),
            padding: const EdgeInsets.all(6),
            child: ClipOval(child: Image.asset('assets/logo.png', fit: BoxFit.cover)),
          ),
          const SizedBox(height: 26),
          const Text('SHINE',
              style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 2)),
          const SizedBox(height: 4),
          const Text('Services Hub for Integrated Network Excellence',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFFCFE3FF), fontSize: 12.5, fontStyle: FontStyle.italic)),
          const SizedBox(height: 30),
          SizedBox(
            width: 180,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress <= 5 ? null : progress / 100,
                minHeight: 5,
                color: kYellow,
                backgroundColor: Colors.white24,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text('Memuat aplikasi...', style: TextStyle(color: Colors.white70, fontSize: 12)),
        ]),
      ),
    );
  }
}

class _OfflineView extends StatelessWidget {
  const _OfflineView({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 92,
            height: 92,
            decoration: const BoxDecoration(color: Color(0xFFEFF5FF), shape: BoxShape.circle),
            child: const Icon(Icons.wifi_off_rounded, size: 44, color: kNavy),
          ),
          const SizedBox(height: 22),
          const Text('Tidak ada koneksi',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
          const SizedBox(height: 8),
          const Text('SHINE butuh internet untuk memuat data.\nPeriksa koneksi lalu coba lagi.',
              textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF64748B), height: 1.4)),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Coba lagi'),
            style: FilledButton.styleFrom(
              backgroundColor: kNavy,
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ]),
      ),
    );
  }
}
