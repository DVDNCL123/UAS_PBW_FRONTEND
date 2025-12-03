class ApiConfig {
  // --------------------------------------------------------
  // 1. URL LARAVEL (API INTERNAL)
  // --------------------------------------------------------
  // PENTING:
  // - Kalau pakai Emulator Android: Gunakan '10.0.2.2'
  // - Kalau pakai HP Asli: Gunakan IP Laptop (misal '192.168.1.5')
  static const String baseUrl = "http://10.0.2.2:8000/api";

  // --------------------------------------------------------
  // 2. API EKSTERNAL (BERITA KESEHATAN)
  // --------------------------------------------------------
  // Ganti dengan API KEY yang kamu dapat dari newsapi.org
  static const String newsApiKey = "d26b89a31b9d44bfaa35c088614ce7b0";
  static const String newsBaseUrl = "https://newsapi.org/v2";
}
