class VideoPanduan {
  final String judul;
  final String keterangan;
  final String sumber;
  final bool isStreaming;

  VideoPanduan({
    required this.judul,
    required this.keterangan,
    required this.sumber,
    required this.isStreaming,
  });
}

List<VideoPanduan> daftarVideoPanduan = [
  VideoPanduan(
    judul: 'Panduan Tap Kartu & Naik Transjakarta',
    keterangan: 'Video Streaming Edukasi Penumpang',
    sumber: 'https://youtube.com/shorts/cYiFaPdMFKk?si=UEK2iYh8CxxmnaJo',
    isStreaming: true,
  ),
  VideoPanduan(
    judul: 'Informasi Jalur Koridor 1 Blok M - Kota',
    keterangan: 'Video Streaming Kondisi Jalur',
    sumber: 'https://youtube.com/shorts/cYiFaPdMFKk?si=UEK2iYh8CxxmnaJo',
    isStreaming: true,
  ),
];
