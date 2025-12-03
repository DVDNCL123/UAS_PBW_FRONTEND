import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/medicine_model.dart';

class DetailMedicineScreen extends StatelessWidget {
  final Medicine medicine;

  const DetailMedicineScreen({super.key, required this.medicine});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // Membuat gambar memenuhi bagian atas layar (Sliver)
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300.0,
            pinned: true,
            backgroundColor: Colors.teal,
            flexibleSpace: FlexibleSpaceBar(
              background:
                  medicine.image != null && medicine.image!.contains('http')
                  ? Image.network(
                      medicine.image!,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(
                        color: Colors.teal[50],
                        child: const Icon(
                          Icons.medication,
                          size: 100,
                          color: Colors.teal,
                        ),
                      ),
                    )
                  : Container(
                      color: Colors.teal[50],
                      child: const Icon(
                        Icons.medication,
                        size: 100,
                        color: Colors.teal,
                      ),
                    ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nama Obat
                    Text(
                      medicine.name,
                      style: GoogleFonts.poppins(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Harga
                    Text(
                      "Rp ${medicine.price}",
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Colors.orange[800],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Garis Pembatas
                    const Divider(thickness: 1),
                    const SizedBox(height: 16),

                    // Judul Deskripsi
                    Text(
                      "Deskripsi & Kegunaan",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal[800],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Isi Deskripsi
                    Text(
                      medicine.description,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        color: Colors.grey[700],
                        height: 1.6, // Jarak antar baris biar enak dibaca
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
      // Tombol Beli (Hiasan saja)
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Fitur Transaksi belum tersedia")),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            "Beli Sekarang",
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
