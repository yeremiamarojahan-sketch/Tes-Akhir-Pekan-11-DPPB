class HalteTransjakarta {
  final String namaHalte;
  final String koridor;
  final String pathAudio;

  HalteTransjakarta({
    required this.namaHalte,
    required this.koridor,
    required this.pathAudio,
  });
}

List<HalteTransjakarta> daftarHalteTransjakarta = [
  HalteTransjakarta(
    namaHalte: 'Halte Blok M',
    koridor: 'Koridor 1 (Blok M - Kota)',
    pathAudio: 'audio/pengumuman_blok_m.mp3',
  ),
  HalteTransjakarta(
    namaHalte: 'Halte Bundaran HI',
    koridor: 'Koridor 1 (Blok M - Kota)',
    pathAudio: 'audio/pengumuman_bundaran_hi.mp3',
  ),
  HalteTransjakarta(
    namaHalte: 'Halte Dukuh Atas',
    koridor: 'Koridor 1 (Transit LRT & KRL)',
    pathAudio: 'audio/pengumuman_dukuh_atas.mp3',
  ),
  HalteTransjakarta(
    namaHalte: 'Halte Monas',
    koridor: 'Koridor 1 (Arah Stasiun Kota)',
    pathAudio: 'audio/pengumuman_monas.mp3',
  ),
];