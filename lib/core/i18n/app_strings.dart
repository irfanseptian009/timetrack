import 'app_locale.dart';

/// Lightweight, type-safe localization. One instance per [AppLang]; screens
/// read it through `stringsProvider`. Keeps i18n simple without the ARB
/// toolchain while still being exhaustive and compile-checked.
class AppStrings {
  const AppStrings(this.lang);

  final AppLang lang;

  bool get _id => lang == AppLang.id;
  String _t(String id, String en) => _id ? id : en;

  // ---- Common ----
  String get appName => 'TimeTrack Pro';
  String get save => _t('Simpan', 'Save');
  String get cancel => _t('Batal', 'Cancel');
  String get delete => _t('Hapus', 'Delete');
  String get edit => _t('Edit', 'Edit');
  String get add => _t('Tambah', 'Add');
  String get apply => _t('Terapkan', 'Apply');
  String get close => _t('Tutup', 'Close');
  String get ok => 'OK';
  String get all => _t('Semua', 'All');
  String get reset => _t('Reset', 'Reset');
  String get search => _t('Cari', 'Search');
  String get share => _t('Bagikan', 'Share');
  String get processing => _t('Memproses...', 'Processing...');
  String get cancelled => _t('Aksi dibatalkan.', 'Action cancelled.');
  String get use => _t('Pakai', 'Use');
  String get none => _t('Tidak ada', 'None');
  String get yesterday => _t('Kemarin', 'Yesterday');

  // ---- Nav ----
  String get navHome => _t('Beranda', 'Home');
  String get navHistory => _t('Riwayat', 'History');
  String get navAttendance => _t('Absensi', 'Attendance');
  String get navPhotos => _t('Foto', 'Photos');
  String get navInsights => _t('Wawasan', 'Insights');
  String get navProfile => _t('Profil', 'Profile');

  // ---- Onboarding ----
  String get onboardSkip => _t('Lewati', 'Skip');
  String get onboardNext => _t('Lanjut', 'Next');
  String get onboardStart => _t('Mulai Sekarang', 'Get Started');
  String get onboardTitle1 =>
      _t('Foto kerja berstempel', 'Stamped work photos');
  String get onboardDesc1 => _t(
        'Abadikan pekerjaan dengan watermark waktu, lokasi & proyek — bukti kerja yang tepercaya.',
        'Capture your work with time, location & project watermark — trustworthy proof of work.',
      );
  String get onboardTitle2 =>
      _t('Rapi per proyek & klien', 'Organized by project & client');
  String get onboardDesc2 => _t(
        'Cari, filter, dan ekspor laporan PDF/ZIP per proyek dalam hitungan detik.',
        'Search, filter, and export PDF/ZIP reports per project in seconds.',
      );
  String get onboardTitle3 => _t('Wawasan yang berguna', 'Insights that matter');
  String get onboardDesc3 => _t(
        'Pantau aktivitas dan tren produktivitas dalam grafik yang jernih.',
        'Track activity and productivity trends in clear charts.',
      );

  // ---- Onboarding: usage mode ----
  String get modeTitle => _t('Pilih cara pakaimu', 'Choose how you work');
  String get modeSub => _t(
        'Bisa diubah kapan saja di halaman Profil.',
        'You can change this anytime in Profile.',
      );
  String get modePhotoOnly => _t('Foto Kerja Saja', 'Photo Mark Only');
  String get modePhotoOnlyDesc => _t(
        'Kamera + watermark, galeri per proyek, dan ekspor laporan.',
        'Camera + watermark, per-project gallery, and report exports.',
      );
  String get modeWithAttendance =>
      _t('Foto + Pencatat Jam Kerja', 'Photos + Hours Tracker');
  String get modeWithAttendanceDesc => _t(
        'Tambahkan tab absensi pribadi: check-in/out offline, target harian, lembur.',
        'Adds a personal attendance tab: offline check-in/out, daily target, overtime.',
      );

  // ---- Login ----
  String get loginTagline =>
      _t('Absensi & produktivitas, dalam satu ketukan.',
          'Smart attendance & productivity in one tap.');
  String get email => 'Email';
  String get password => _t('Kata sandi', 'Password');
  String get signIn => _t('Masuk', 'Sign In');
  String get continueAsGuest => _t('Lanjut sebagai Tamu', 'Continue as Guest');
  String get loginError =>
      _t('Email dan kata sandi wajib diisi.', 'Email and password are required.');

  // ---- Home ----
  String get greetingMorning => _t('Selamat pagi', 'Good morning');
  String get greetingAfternoon => _t('Selamat siang', 'Good afternoon');
  String get greetingEvening => _t('Selamat malam', 'Good evening');
  String get readyToWork => _t('Siap mulai bekerja', 'Ready to start working');
  String get working => _t('Sedang bekerja', 'Working');
  String get onBreak => _t('Sedang istirahat', 'On break');
  String get off => _t('Libur', 'Off');
  String get checkIn => _t('Check In', 'Check In');
  String get checkOut => _t('Check Out', 'Check Out');
  String get startBreak => _t('Istirahat', 'Break');
  String get endBreak => _t('Lanjut Kerja', 'Resume');
  String get liveDuration => _t('Durasi kerja berjalan', 'Live work duration');
  String get todayHours => _t('Jam hari ini', 'Today');
  String get weekHours => _t('Jam minggu ini', 'This week');
  String get overtime => _t('Lembur', 'Overtime');
  String get sessionsToday => _t('Sesi', 'Sessions');
  String get todayTimeline => _t('Lini masa hari ini', "Today's timeline");
  String get noSessionToday =>
      _t('Belum ada sesi hari ini.', 'No sessions yet today.');
  String get quickActions => _t('Aksi cepat', 'Quick actions');
  String get takePhoto => _t('Ambil Foto', 'Take Photo');
  String get viewHistory => _t('Lihat Riwayat', 'View History');
  String get checkedInAt => _t('Check-in pukul', 'Checked in at');
  String get location => _t('Lokasi', 'Location');
  String get targetReached => _t('Target tercapai 🎉', 'Target reached 🎉');
  String dailyTargetProgress(String done, String target) =>
      _t('$done dari target $target', '$done of $target target');

  // ---- Photo-first home ----
  String get homeHeroTitle => _t('Dokumentasi Kerja', 'Work Documentation');
  String get homeHeroSub => _t(
        'Foto berstempel waktu, lokasi & proyek — siap jadi laporan.',
        'Photos stamped with time, location & project — report-ready.',
      );
  String get openGallery => _t('Galeri', 'Gallery');
  String get photosToday => _t('Foto hari ini', 'Photos today');
  String get photosWeek => _t('Minggu ini', 'This week');
  String get projectsLabel => _t('Proyek', 'Projects');
  String get clientsLabel => _t('Klien', 'Clients');
  String get recentPhotos => _t('Terbaru', 'Recent');
  String get seeAll => _t('Lihat semua', 'See all');
  String get monthPhotos => _t('Foto bulan ini', 'Photos this month');
  String get photosPerDay =>
      _t('Foto per hari (minggu ini)', 'Photos per day (this week)');
  String get attendanceModeLabel => _t('Mode absensi', 'Attendance mode');
  String get attendanceModeSub => _t(
        'Tampilkan tab pencatat jam kerja pribadi',
        'Show the personal hours-tracker tab',
      );
  String get firstPhotoPrompt => _t('Ambil foto pertamamu', 'Take your first photo');
  String get verifiedBadge => _t('Terverifikasi', 'Verified');
  String quickProjectsCount(int n) =>
      _t('$n proyek aktif', '$n active projects');
  String get watermarkOn => _t('Aktif', 'On');
  String get watermarkOff => _t('Nonaktif', 'Off');
  String get browseAllPhotos => _t('Semua Foto', 'All Photos');
  String get takeFromGallery => _t('Galeri', 'Gallery');

  // ---- History ----
  String get calendar => _t('Kalender', 'Calendar');
  String get timeline => _t('Lini Masa', 'Timeline');
  String get filterToday => _t('Hari ini', 'Today');
  String get filterWeekly => _t('Minggu', 'Weekly');
  String get filterMonthly => _t('Bulan', 'Monthly');
  String get noRecords =>
      _t('Belum ada catatan absensi.', 'No attendance records yet.');
  String get timeIn => _t('Masuk', 'In');
  String get timeOut => _t('Keluar', 'Out');
  String get duration => _t('Durasi', 'Duration');
  String get active => _t('Aktif', 'Active');
  String sessionsOn(String date) => _t('Sesi pada $date', 'Sessions on $date');
  String get tapDayHint =>
      _t('Ketuk tanggal untuk melihat sesi.', 'Tap a date to see sessions.');
  String get addManual => _t('Tambah Manual', 'Add Manually');

  // ---- Session detail ----
  String get sessionDetail => _t('Detail Sesi', 'Session Detail');
  String get editSession => _t('Edit Sesi', 'Edit Session');
  String get newSession => _t('Sesi Baru', 'New Session');
  String get deleteSession => _t('Hapus sesi?', 'Delete this session?');
  String get deleteSessionBody => _t(
      'Tindakan ini tidak bisa dibatalkan.', 'This action cannot be undone.');
  String get checkInTime => _t('Waktu masuk', 'Check-in time');
  String get checkOutTime => _t('Waktu keluar', 'Check-out time');
  String get netDuration => _t('Durasi bersih', 'Net duration');
  String get breakTime => _t('Istirahat', 'Break');
  String get noteLabel => _t('Catatan', 'Note');
  String get openInMaps => _t('Buka di Peta', 'Open in Maps');
  String get sessionSaved => _t('Sesi tersimpan.', 'Session saved.');
  String get sessionDeleted => _t('Sesi dihapus.', 'Session deleted.');
  String get manualBadge => _t('Manual', 'Manual');
  String get setTime => _t('Atur waktu', 'Set time');
  String get checkOutBeforeIn => _t(
      'Waktu keluar harus setelah waktu masuk.',
      'Check-out must be after check-in.');

  // ---- Photos ----
  String get jobPhoto => _t('Foto Kerja', 'Job Photo');
  String photoSelected(int n) => _t('$n dipilih', '$n selected');
  String get selectAll => _t('Pilih semua', 'Select all');
  String get batchEdit => _t('Edit massal', 'Batch edit');
  String get exportPdf => _t('Export PDF', 'Export PDF');
  String get exportZip => _t('Export ZIP', 'Export ZIP');
  String get projectReport => _t('Laporan proyek', 'Project report');
  String get gallery => _t('Galeri', 'Gallery');
  String proofsStored(int n) =>
      _t('$n bukti kerja tersimpan offline', '$n work proofs stored offline');
  String get quickTags => _t('Tag cepat', 'Quick tags');
  String get searchPhotosHint => _t(
      'Cari catatan, proyek, klien, lokasi, tag...',
      'Search notes, project, client, location, tag...');
  String get quickProjects => _t('Proyek cepat', 'Quick projects');
  String get quickClients => _t('Klien cepat', 'Quick clients');
  String get filters => _t('Filter', 'Filters');
  String get noPhotos => _t(
      'Belum ada foto pekerjaan.\nMulai dari tombol Ambil Foto.',
      'No work photos yet.\nStart with the Take Photo button.');
  String get addProjectQuick => _t('Tambah Proyek Cepat', 'Quick Add Project');
  String get addClientQuick => _t('Tambah Klien Cepat', 'Quick Add Client');
  String get projectNameHint => _t('Nama proyek', 'Project name');
  String get clientNameHint => _t('Nama klien', 'Client name');
  String get noProject => _t('Tanpa proyek', 'No project');
  String get deletePhoto => _t('Hapus foto?', 'Delete photo?');
  String get photoDeleted => _t('Foto dihapus.', 'Photo deleted.');
  String get batchMetadata => _t('Edit Metadata Massal', 'Batch Edit Metadata');
  String get optional => _t('opsional', 'optional');
  String get tagsCsvHint => _t('Tag (pisahkan koma)', 'Tags (comma separated)');

  // ---- Photo detail ----
  String get proofDetail => _t('Detail Bukti Kerja', 'Work Proof Detail');
  String get time => _t('Waktu', 'Time');
  String get coordinates => _t('Koordinat', 'Coordinates');
  String get project => _t('Proyek', 'Project');
  String get client => _t('Klien', 'Client');
  String get workNote => _t('Catatan pekerjaan', 'Work note');
  String get saveMetadata => _t('Simpan Metadata', 'Save Metadata');
  String get metadataSaved => _t('Metadata berhasil disimpan.', 'Metadata saved.');
  String get photoNotFound => _t('Foto tidak ditemukan.', 'Photo not found.');

  // ---- Insights ----
  String get insights => _t('Wawasan', 'Insights');
  String get monthHours => _t('Jam bulan ini', 'Month hours');
  String get completed => _t('Selesai', 'Completed');
  String get weeklyHours => _t('Jam per hari (minggu ini)', 'Hours per day (this week)');
  String get monthlyTrend => _t('Tren 4 minggu', '4-week trend');
  String get projectBreakdown => _t('Proyek teratas', 'Top projects');
  String get noData => _t('Belum ada data.', 'No data yet.');
  String get exportCsv => _t('Export CSV', 'Export CSV');
  String get csvReady => _t('CSV siap dibagikan.', 'CSV export is ready.');
  String get pdfReady => _t('PDF siap dibagikan.', 'PDF export is ready.');
  String exportFailed(String e) => _t('Ekspor gagal: $e', 'Export failed: $e');
  String get streak => _t('Hari beruntun', 'Day streak');
  String get mostProductive => _t('Hari terproduktif', 'Most productive');
  String get avgCheckIn => _t('Rata-rata masuk', 'Avg check-in');
  String get longestSession => _t('Sesi terlama', 'Longest session');
  String get highlights => _t('Sorotan', 'Highlights');
  String get thisWeek => _t('Minggu ini', 'This week');
  String get photoGoalTitle => _t('Target Foto Bulanan', 'Monthly Photo Goal');
  String photoGoalProgress(int done, int target) =>
      _t('$done dari $target foto', '$done of $target photos');
  String get goalInProgressLabel => _t('Sedang berjalan', 'In progress');
  String get goalAchievedLabel => _t('Target tercapai', 'Goal achieved');
  String get topProjectsSpark =>
      _t('Aktivitas 4 minggu terakhir', 'Last 4 weeks activity');

  // ---- Profile / Settings ----
  String get profile => _t('Profil', 'Profile');
  String get settings => _t('Pengaturan', 'Settings');
  String get editProfile => _t('Edit Profil', 'Edit Profile');
  String get name => _t('Nama', 'Name');
  String get role => _t('Jabatan', 'Role');
  String get guest => _t('Tamu', 'Guest');
  String get fieldWorker => _t('Pekerja Lapangan', 'Field Worker');
  String get language => _t('Bahasa', 'Language');
  String get appearance => _t('Tampilan', 'Appearance');
  String get darkMode => _t('Mode gelap', 'Dark mode');
  String get preferences => _t('Preferensi', 'Preferences');
  String get dailyTarget => _t('Target jam harian', 'Daily hour target');
  String get reminders => _t('Pengingat check-in / check-out',
      'Check-in / check-out reminders');
  String get remindersSub =>
      _t('Notifikasi harian pukul 09.00 & 17.00', 'Daily at 9 AM & 5 PM');
  String get officeLocation => _t('Lokasi kantor', 'Office location');
  String get officeNotSet => _t('Belum diatur', 'Not set');
  String get setOfficeHere => _t('Set lokasi saat ini', 'Set current location');
  String get officeRadius => _t('Radius kantor', 'Office radius');
  String get officeSaved => _t('Lokasi kantor disimpan.', 'Office location saved.');
  String distanceFromOffice(String d) =>
      _t('$d dari kantor', '$d from office');
  String get nearOffice =>
      _t('Kamu di dekat kantor — siap check-in?', 'You are near the office — ready to check in?');
  String get watermark => _t('Watermark foto kerja', 'Job photo watermark');
  String get watermarkSub => _t(
      'Tampilkan waktu & lokasi pada foto', 'Show time & location on photos');
  String get watermarkStyle => _t('Gaya watermark', 'Watermark style');
  String get watermarkLogo => _t('Logo watermark', 'Watermark logo');
  String get watermarkPosition => _t('Posisi watermark', 'Watermark position');
  String get watermarkOpacity => _t('Opasitas watermark', 'Watermark opacity');
  String get watermarkSize => _t('Ukuran watermark', 'Watermark size');
  String get pickLogo => _t('Pilih logo', 'Pick logo');
  String get removeLogo => _t('Hapus logo', 'Remove logo');
  String get dataAndBackup => _t('Data & Cadangan', 'Data & Backup');
  String get backup => _t('Backup Foto Kerja (ZIP)', 'Back up Job Photos (ZIP)');
  String get backupSub =>
      _t('Ekspor semua foto + metadata lokal', 'Export all photos + metadata');
  String get restore => _t('Restore Backup (ZIP)', 'Restore Backup (ZIP)');
  String get restoreSub =>
      _t('Impor data foto dari file ZIP', 'Import photos from a ZIP file');
  String get backupCreated => _t('Backup berhasil dibuat.', 'Backup created.');
  String restoreDone(int n) =>
      _t('Restore selesai: $n item.', 'Restore complete: $n items.');
  String get about => _t('Tentang', 'About');
  String get monetization => _t('Monetisasi Iklan', 'Ad Monetization');
  String get monetizationSub => _t(
      'Banner di halaman Foto/Wawasan. Interstitial setelah aksi non-kritis.',
      'Banners on Photos/Insights. Interstitial after non-critical actions.');
  String get privacyPolicy => _t('Kebijakan Privasi', 'Privacy Policy');
  String get privacyPolicySub => _t(
      'Baca cara kami menangani data kamu', "Read how we handle your data");
  String get adPrivacyPreferences =>
      _t('Preferensi Privasi Iklan', 'Ad Privacy Preferences');
  String get adPrivacyPreferencesSub => _t(
      'Kelola persetujuan personalisasi iklan (GDPR/CCPA)',
      'Manage your ad personalization consent (GDPR/CCPA)');
  String get contactSupport => _t('Hubungi Dukungan', 'Contact Support');
  String get contactSupportSub =>
      _t('Kirim email untuk bantuan atau masukan', 'Email us for help or feedback');
  String get linkOpenFailed =>
      _t('Tidak bisa membuka tautan.', "Couldn't open the link.");
  String get signOut => _t('Keluar', 'Sign Out');
  String get signOutConfirm =>
      _t('Keluar dari akun?', 'Sign out of your account?');
  String get offlineMode => _t('Mode Offline Aktif', 'Offline Mode Active');
  String offlineSub(int photos, int records) => _t(
      '$photos foto kerja • $records data absensi',
      '$photos job photos • $records attendance records');
  String get profileSaved => _t('Profil tersimpan.', 'Profile saved.');
  String get hourlyRate => _t('Tarif per jam (opsional)', 'Hourly rate (optional)');

  // ---- Sample / seed data ----
  String get loadSampleData => _t('Muat Data Contoh', 'Load Sample Data');
  String get loadSampleDataSub => _t(
      'Isi foto, absensi & profil contoh untuk demo atau screenshot.',
      'Fill in sample photos, attendance & profile for demos or screenshots.');
  String get clearSampleData => _t('Hapus Data Contoh', 'Clear Sample Data');
  String get clearSampleDataSub => _t(
      'Hapus semua data contoh yang pernah dimuat.',
      'Remove all previously loaded sample data.');
  String get loadSampleDataConfirmTitle =>
      _t('Muat data contoh?', 'Load sample data?');
  String get loadSampleDataConfirmBody => _t(
      'Ini menambahkan foto, riwayat absensi, dan profil contoh, serta mengaktifkan mode absensi agar semua fitur bisa dipratinjau.',
      'This adds sample photos, attendance history, and a profile, and turns on attendance mode so every feature can be previewed.');
  String get clearSampleDataConfirmTitle =>
      _t('Hapus data contoh?', 'Clear sample data?');
  String get clearSampleDataConfirmBody => _t(
      'Semua foto dan absensi contoh yang pernah dimuat akan dihapus permanen.',
      'All previously loaded sample photos and attendance will be permanently deleted.');
  String get sampleDataLoaded => _t('Data contoh berhasil dimuat.', 'Sample data loaded.');
  String get sampleDataCleared =>
      _t('Data contoh berhasil dihapus.', 'Sample data cleared.');
  String get noSampleData =>
      _t('Belum ada data contoh yang dimuat.', 'No sample data loaded yet.');

  // ---- Units / time ----
  String get hoursShort => _t('j', 'h');
  String get minutesShort => _t('m', 'm');
  String get hoursWord => _t('jam', 'hours');

  String weekdayShort(int weekday) {
    const id = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    const en = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final index = (weekday - 1).clamp(0, 6);
    return _id ? id[index] : en[index];
  }
}
