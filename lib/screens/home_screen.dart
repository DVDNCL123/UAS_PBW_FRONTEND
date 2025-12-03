import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';
import '../models/medicine_model.dart';
import '../models/news_model.dart';
import 'login_screen.dart';
import 'add_edit_medicine_screen.dart'; // Halaman Tambah/Edit
import 'detail_medicine_screen.dart'; // Halaman Detail (View User)

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? userName;
  String? userRole;

  // --- 1. VARIABEL SEARCH ---
  final TextEditingController _searchController = TextEditingController();
  String _searchText = "";

  // Variabel untuk menampung data (Future)
  late Future<List<Medicine>> _futureMedicines;
  late Future<List<News>> _futureNews;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _futureMedicines = fetchMedicines();
    _futureNews = fetchNews();

    // --- 2. LISTENER SEARCH ---
    _searchController.addListener(() {
      setState(() {
        _searchText = _searchController.text.toLowerCase();
      });
    });
  }

  // 1. Load Data User
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('name') ?? 'User';
      userRole = prefs.getString('role'); // 'admin' atau 'user'
    });
  }

  // 2. Ambil Data Obat
  Future<List<Medicine>> fetchMedicines() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/medicines'),
      );
      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        return jsonResponse.map((data) => Medicine.fromJson(data)).toList();
      } else {
        throw Exception('Gagal memuat data obat');
      }
    } catch (e) {
      throw Exception('Error koneksi: $e');
    }
  }

  // 3. Ambil Berita (NewsAPI)
  Future<List<News>> fetchNews() async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConfig.newsBaseUrl}/top-headlines?country=us&category=health&apiKey=${ApiConfig.newsApiKey}',
        ),
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        List articles = jsonResponse['articles'];
        return articles
            .where((article) => article['urlToImage'] != null)
            .take(5)
            .map((data) => News.fromJson(data))
            .toList();
      } else {
        throw Exception('Gagal memuat berita');
      }
    } catch (e) {
      throw Exception('Error koneksi berita: $e');
    }
  }

  // 4. Logout
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  // 5. Hapus Obat (Admin)
  Future<void> _deleteMedicine(int id) async {
    bool confirm =
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Hapus Obat?'),
            content: const Text('Data yang dihapus tidak bisa dikembalikan.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Hapus', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ) ??
        false;

    if (confirm) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/medicines/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      setState(() {
        _futureMedicines = fetchMedicines();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      // --- APP BAR ---
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, ${userName ?? "..."}',
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.teal[100]),
            ),
            Text(
              'Apotek Sehat',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
            tooltip: 'Keluar',
          ),
        ],
      ),

      // --- TOMBOL TAMBAH (FAB) ---
      floatingActionButton: userRole == 'admin'
          ? FloatingActionButton(
              onPressed: () async {
                final refresh = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddEditMedicineScreen(),
                  ),
                );
                if (refresh == true) {
                  setState(() {
                    _futureMedicines = fetchMedicines();
                  });
                }
              },
              backgroundColor: Colors.teal,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,

      // --- BODY UTAMA ---
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _futureMedicines = fetchMedicines();
            _futureNews = fetchNews();
          });
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. BERITA KESEHATAN
              Text(
                'Berita Kesehatan Terkini',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal[800],
                ),
              ),
              const SizedBox(height: 10),

              SizedBox(
                height: 180,
                child: FutureBuilder<List<News>>(
                  future: _futureNews,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting)
                      return const Center(child: CircularProgressIndicator());
                    if (snapshot.hasError)
                      return const Center(child: Text("Gagal memuat berita"));
                    if (!snapshot.hasData || snapshot.data!.isEmpty)
                      return const Center(
                        child: Text("Tidak ada berita saat ini."),
                      );

                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: snapshot.data!.length,
                      itemBuilder: (context, index) {
                        final news = snapshot.data![index];
                        return Container(
                          width: 280,
                          margin: const EdgeInsets.only(right: 12, bottom: 5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.2),
                                blurRadius: 5,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(12),
                                ),
                                child: news.urlToImage != null
                                    ? Image.network(
                                        news.urlToImage!,
                                        height: 100,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (ctx, error, stackTrace) =>
                                                Container(
                                                  height: 100,
                                                  color: Colors.grey[300],
                                                  child: const Icon(
                                                    Icons.broken_image,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                      )
                                    : Container(
                                        height: 100,
                                        width: double.infinity,
                                        color: Colors.teal[100],
                                        child: const Icon(
                                          Icons.article,
                                          color: Colors.teal,
                                        ),
                                      ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Text(
                                  news.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // 2. SEARCH BAR
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Cari nama obat...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 0,
                    horizontal: 20,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3. KATALOG OBAT
              Text(
                'Katalog Obat',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal[800],
                ),
              ),
              const SizedBox(height: 10),

              FutureBuilder<List<Medicine>>(
                future: _futureMedicines,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting)
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  if (snapshot.hasError)
                    return Center(
                      child: Text("Gagal memuat obat: ${snapshot.error}"),
                    );
                  if (!snapshot.hasData || snapshot.data!.isEmpty)
                    return const Center(child: Text("Belum ada data obat."));

                  // --- LOGIKA FILTER SEARCH ---
                  final filteredList = snapshot.data!.where((medicine) {
                    return medicine.name.toLowerCase().contains(_searchText);
                  }).toList();

                  if (filteredList.isEmpty)
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: Text("Obat tidak ditemukan"),
                      ),
                    );

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.75,
                        ),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final medicine = filteredList[index];

                      return InkWell(
                        onTap: () async {
                          // --- LOGIKA KLIK KARTU ---
                          if (userRole == 'admin') {
                            // ADMIN -> EDIT DATA
                            final refresh = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    AddEditMedicineScreen(medicine: medicine),
                              ),
                            );
                            if (refresh == true) {
                              setState(() {
                                _futureMedicines = fetchMedicines();
                              });
                            }
                          } else {
                            // USER BIASA -> LIHAT DETAIL (Pindah Halaman)
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    DetailMedicineScreen(medicine: medicine),
                              ),
                            );
                          }
                        },
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.teal[50],
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(12),
                                    ),
                                  ),
                                  child:
                                      medicine.image != null &&
                                          medicine.image!.contains('http')
                                      ? ClipRRect(
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(12),
                                              ),
                                          child: Image.network(
                                            medicine.image!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (c, e, s) =>
                                                const Icon(
                                                  Icons.medication,
                                                  size: 50,
                                                  color: Colors.teal,
                                                ),
                                          ),
                                        )
                                      : const Icon(
                                          Icons.medication,
                                          size: 50,
                                          color: Colors.teal,
                                        ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      medicine.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      "Rp ${medicine.price}",
                                      style: GoogleFonts.poppins(
                                        color: Colors.orange[800],
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    if (userRole == 'admin')
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: InkWell(
                                          onTap: () =>
                                              _deleteMedicine(medicine.id),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: Colors.red[50],
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.red,
                                              size: 20,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
