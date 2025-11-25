import 'package:Aselen/tools/theme.dart';
import 'package:flutter/material.dart';

class AboutScreen extends StatefulWidget {
  static const String id = 'about_screen';

  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBackgroundColor,
      appBar: AppBar(
        backgroundColor: darkBackgroundColor,
        title: Text(
          'What is Aselen?',
          style: whiteTextStyle.copyWith(fontWeight: semiBold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildExpansionTile(
            icon: Icons.looks_one_rounded,
            iconColor: Colors.blue,
            title: 'Apa itu Asma?',
            contentWidget: RichText(
              textAlign: TextAlign.justify,
              text: TextSpan(
                style: greyTextStyle.copyWith(height: 1.5), // Default style
                children: <TextSpan>[
                  const TextSpan(
                    text:
                        'Asma adalah penyakit pernapasan kronis yang tidak menular (PTM) yang mempengaruhi saluran udara di paru-paru. Penyakit ini ditandai oleh peradangan, pembengkakan mukosa, dan penyempitan saluran udara kecil (bronkus), yang sering kali juga disertai peningkatan produksi lendir.\n\nKondisi peradangan ini membuat saluran udara menjadi hipersensitif terhadap berbagai rangsangan. Meskipun ',
                  ),
                  TextSpan(
                    text: 'tidak ada obatnya',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text:
                        ', asma adalah kondisi yang dapat dikelola (manageable) secara efektif dengan perawatan yang tepat dan penyesuaian gaya hidup.',
                  ),
                ],
              ),
            ),
            initiallyExpanded: true, // This one starts expanded
          ),
          const SizedBox(height: 16),
          _buildExpansionTile(
            icon: Icons.looks_two_rounded,
            iconColor: Colors.orange,
            title: 'Dampak dan Statistik',
            contentWidget: RichText(
              textAlign: TextAlign.justify,
              text: TextSpan(
                style: greyTextStyle.copyWith(height: 1.5), // Default style
                children: <TextSpan>[
                  TextSpan(
                    text: '• Global: ',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(text: 'Asma mempengaruhi sekitar '),
                  TextSpan(
                    text: '262 juta orang',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(text: ' pada tahun 2019 dan menyebabkan '),
                  TextSpan(
                    text: '455.000 kematian',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text:
                        '. Sebagian besar kematian terkait asma terjadi di negara berpenghasilan rendah dan menengah (WHO, 2022).\n\n',
                  ),
                  TextSpan(
                    text: '• Indonesia: ',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text:
                        'Hingga akhir tahun 2020, jumlah penderita asma di Indonesia diperkirakan sebanyak ',
                  ),
                  TextSpan(
                    text: '4,5% dari total populasi',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(text: ', atau sekitar '),
                  TextSpan(
                    text: '12 juta orang lebih',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(text: ' (Kemenkes, 2020).'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildExpansionTile(
            icon: Icons.looks_3_rounded,
            iconColor: Colors.yellow,
            title: 'Gejala Umum',
            contentWidget: RichText(
              textAlign: TextAlign.justify,
              text: TextSpan(
                style: greyTextStyle.copyWith(height: 1.5),
                children: <TextSpan>[
                  const TextSpan(
                    text:
                        'Gejala asma dapat bervariasi pada setiap orang, mulai dari ringan hingga berat. Indikator kuncinya meliputi:\n\n',
                  ),
                  TextSpan(
                    text: '• Batuk: ',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text: 'Seringkali memburuk di malam hari atau dini hari.\n',
                  ),
                  TextSpan(
                    text: '• Mengi (Wheezing): ',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text:
                        'Suara siulan saat Anda bernapas (terutama saat menghembuskan napas).\n',
                  ),
                  TextSpan(
                    text: '• Sesak Napas: ',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text: 'Kesulitan bernapas atau merasa kehabisan napas.\n',
                  ),
                  TextSpan(
                    text: '• Sesak Dada: ',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text: 'Perasaan kencang atau tertekan di dada.\n\n',
                  ),
                  const TextSpan(
                    text:
                        'Gejala-gejala ini dapat diperburuk oleh infeksi pernapasan seperti pilek atau flu. Serangan asma terjadi ketika gejala-gejala ini tiba-tiba memburuk dan memerlukan perhatian medis segera.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildExpansionTile(
            icon: Icons.looks_4_rounded,
            iconColor: Colors.red,
            title: 'Faktor Pemicu',
            contentWidget: RichText(
              textAlign: TextAlign.justify,
              text: TextSpan(
                style: greyTextStyle.copyWith(height: 1.5),
                children: <TextSpan>[
                  const TextSpan(
                    text:
                        'Mengidentifikasi dan menghindari pemicu adalah bagian penting dari pengelolaan asma. Faktor pemicu dapat dibagi menjadi beberapa kategori:\n\n',
                  ),
                  TextSpan(
                    text: '1. Faktor Genetika\n',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text:
                        'Adanya kesamaan genetik dalam keluarga yang memiliki riwayat penyakit asma. Menurut Asthma and Allergy Foundation of America (AAFA), seorang anak berisiko tinggi jika kedua orang tuanya mengidap asma, dan risiko ini menjadi lebih tinggi jika sang ibu yang mengidapnya (MayapadaHospital, 2017).\n\n',
                  ),
                  TextSpan(
                    text: '2. Faktor Lingkungan (Alergen dan Iritan)\n',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(text: '• '),
                  TextSpan(
                    text: 'Alergen: ',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text:
                        'Debu, tungau debu, serbuk bunga, bulu hewan, spora jamur, dan partikel dari kecoak.\n',
                  ),
                  const TextSpan(text: '• '),
                  TextSpan(
                    text: 'Iritan: ',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text:
                        'Polusi udara, asap rokok, asap kimia, udara dingin, dan kondisi ruangan yang lembab atau berjamur.\n\n',
                  ),
                  TextSpan(
                    text: '3. Pemicu Kambuh Lainnya\n',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(text: '• '),
                  TextSpan(
                    text: 'Aktivitas Fisik: ',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text:
                        'Aktivitas yang berlebihan atau olahraga (dikenal sebagai exercise-induced asthma).\n',
                  ),
                  const TextSpan(text: '• '),
                  TextSpan(
                    text: 'Emosi dan Stres: ',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text:
                        'Emosi yang berlebihan, stres, atau hiperventilasi.\n',
                  ),
                  const TextSpan(text: '• '),
                  TextSpan(
                    text: 'Infeksi: ',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(text: 'Infeksi pernapasan seperti flu.\n'),
                  const TextSpan(text: '• '),
                  TextSpan(
                    text: 'Obat-obatan: ',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text:
                        'Beberapa jenis obat seperti beta-blocker atau aspirin.\n',
                  ),
                  const TextSpan(text: '• '),
                  TextSpan(
                    text: 'Lain-lain: ',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text:
                        'Penyakit Reflux Gastroesophageal (GERD), makanan atau minuman yang mengandung sulfat, dan suhu yang terlalu rendah.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildExpansionTile(
            icon: Icons.looks_5_rounded,
            iconColor: Colors.green,
            title: 'Inovasi Aselen',
            contentWidget: RichText(
              textAlign: TextAlign.justify,
              text: TextSpan(
                style: greyTextStyle.copyWith(height: 1.5),
                children: <TextSpan>[
                  const TextSpan(
                    text:
                        'Karena asma adalah penyakit kronis, pemantauan dan penanganan yang tepat sangat penting. Salah satu inovasi yang dijelaskan adalah ',
                  ),
                  TextSpan(
                    text: 'ASELEN (Asthma Electric Necklace).\n\n',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(text: '• '),
                  TextSpan(
                    text: 'Apa itu ASELEN? ',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text:
                        'Ini adalah inovasi alat kesehatan (berbentuk kalung) untuk memonitor penderita asma secara kontinyu.\n\n',
                  ),
                  const TextSpan(text: '• '),
                  TextSpan(
                    text: 'Apa yang Dipantau? ',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text:
                        'Alat ini mendeteksi parameter risiko utama seperti suhu, denyut nadi, aliran napas, dan frekuensi suara nafas.\n\n',
                  ),
                  const TextSpan(text: '• '),
                  TextSpan(
                    text: 'Fitur Utama:\n',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text:
                        '1. Notifikasi: Memberikan notifikasi kepada dokter jika parameter melebihi standar yang ditentukan.\n2. Smart Inhaler: Terhubung dengan sistem smart inhaler untuk membantu mengembalikan fungsi paru-paru saat serangan.\n3. Telemonitoring: Membantu dokter memantau pasien dari jarak jauh.\n\n',
                  ),
                  const TextSpan(text: '• '),
                  TextSpan(
                    text: 'Fungsi dan Tujuan:\n',
                    style: whiteTextStyle.copyWith(fontWeight: bold),
                  ),
                  const TextSpan(
                    text:
                        '1. Rekam Medis: Menyediakan data untuk evaluasi penanganan.\n2. Pencegahan Dini: Memberikan indikasi sedini mungkin sebelum terjadinya asma berat.\n3. Notifikasi Gawat Darurat: Mengenali indikasi asma berat dan memberi notifikasi gawat darurat ke dokter.\n\n',
                  ),
                  const TextSpan(
                    text:
                        'Tujuan utamanya adalah untuk mendeteksi kejadian berbahaya (seperti asma attack), menurunkan angka kematian, dan meningkatkan kualitas hidup pasien.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        color: darkBackgroundColor,
        padding: const EdgeInsets.all(16.0),
        child: Text(
          'Disclaimer: This information is for educational purposes only. Always consult a healthcare professional for medical advice.',
          style: greyTextStyle.copyWith(fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildExpansionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget contentWidget, // Changed from String to Widget
    bool initiallyExpanded = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: numberBackgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        iconColor: whiteColor,
        collapsedIconColor: whiteColor,
        title: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: whiteTextStyle.copyWith(
                fontWeight: semiBold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20),
            child: contentWidget, // Use the widget directly
          ),
        ],
      ),
    );
  }
}
