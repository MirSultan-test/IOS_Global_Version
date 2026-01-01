// import 'package:sqflite/sqflite.dart';
// import 'package:path/path.dart';
//
// class DatabaseHelper2 {
//   static final _databaseName = "StaticTextDatabase.db";
//   static final _databaseVersion = 1;
//
//   static final table = 'static_text';
//
//   static final columnId = 'id';
//   static final english = 'english';
//   static final thai = 'thai';
//   static final chinese = 'chinese';
//   static final filip = 'filip';
//   static final malay = 'malay';
//   static final vietnam = 'vietnam';
//   static final indonesia = 'indonesia';
//
//   DatabaseHelper2._privateConstructor();
//   static final DatabaseHelper2 instance = DatabaseHelper2._privateConstructor();
//
//   static Database? _database;
//
//   Future<Database> get database async {
//     if (_database != null) return _database!;
//     _database = await _initDatabase();
//     return _database!;
//   }
//
//   Future<Database> _initDatabase() async {
//     String path = join(await getDatabasesPath(), _databaseName);
//     return await openDatabase(path,
//         version: _databaseVersion, onCreate: _onCreate);
//   }
//
//   Future _onCreate(Database db, int version) async {
//     await db.execute('''
//       CREATE TABLE $table (
//         $columnId INTEGER PRIMARY KEY,
//         $english TEXT NOT NULL,
//         $thai TEXT  NOT NULL,
//         $chinese TEXT NOT NULL,
//         $filip TEXT NOT NULL,
//         $malay TEXT NOT NULL,
//         $vietnam TEXT NOT NULL,
//         $indonesia TEXT NOT NULL
//       )
//     ''');
//   }
//
//   Future<int> insert(Map<String, dynamic> row) async {
//     Database db = await instance.database;
//     return await db.insert(table, row);
//   }
//
//   Future<List<Map<String, dynamic>>> queryAllRows() async {
//     Database db = await instance.database;
//     return await db.query(table);
//   }
//
//   Future<void> insertStaticText() async {
//     List<Map<String, dynamic>> rows = [
//       {
//         DatabaseHelper2.english:
//             'Calculate the daily rate of the salary. \n• Deduct a day\'s pay for each day of leave taken.\n• Example: If an employee\'s monthly salary is \$1000 and they take 2 days of leave, the calculation would be:\n\n Daily Rate = Monthly Salary / Working Days in a Month (1000/30 = 33.3)\n\n Net Salary = Monthly Salary − (Number of Leave Days × Daily Rate) (1000 – (2*33.3) = 933.4)',
//         DatabaseHelper2.thai:
//             'คำนวณอัตรารายวันของเงินเดือน\n• หักเงินในแต่ละวันสำหรับวันหยุดที่ได้รับ\n• ตัวอย่าง: หากเงินเดือนต่อเดือนของพนักงานคือ 1000 ดอลลาร์และพวกเขาหยุดงาน 2 วัน การคำนวณจะเป็น:\n\n อัตรารายวัน = เงินเดือนรายเดือน / จำนวนวันทำงานในหนึ่งเดือน (1000/30 = 33.3)\n\n เงินเดือนสุทธิ = เงินเดือนรายเดือน - (จำนวนวันหยุด × อัตรารายวัน) (1000 - (2*33.3) = 933.4)',
//         DatabaseHelper2.chinese:
//             '计算工资的日费率。\n• 每请一天假就扣一天的工资。\n• 例如：如果一名员工的月薪为1000美元，他们请了2天假，则计算如下：\n\n 日费率 = 月薪 / 每月工作天数 (1000/30 = 33.3)\n\n 净工资 = 月薪 - (请假天数 × 日费率) (1000 – (2*33.3) = 933.4)',
//         DatabaseHelper2.indonesia:
//             'Hitung tingkat gaji harian. \n• Dikurangi gaji sehari untuk setiap hari cuti yang diambil.\n• Contoh: Jika gaji bulanan seorang karyawan adalah \$1000 dan mereka mengambil cuti 2 hari, perhitungannya adalah:\n\n Tarif Harian = Gaji Bulanan / Hari Kerja dalam Sebulan (1000/30 = 33,3)\n\n Gaji Bersih = Gaji Bulanan − (Jumlah Hari Cuti × Tarif Harian) (1000 – (2*33,3) = 933,4)',
//         DatabaseHelper2.malay:
//             'Kira kadar harian gaji. \n• Potong gaji sehari untuk setiap hari cuti yang diambil.\n• Contoh: Jika gaji bulanan pekerja ialah \$1000 dan mereka mengambil cuti 2 hari, pengiraan ialah:\n\n Kadar Harian = Gaji Bulanan / Hari Bekerja Dalam Sebulan (1000/30 = 33.3)\n\n Gaji Bersih = Gaji Bulanan − (Bilangan Hari Cuti × Kadar Harian) (1000 – (2*33.3) = 933.4)',
//         DatabaseHelper2.filip:
//             'Kalkulahin ang pang-araw-araw na rate ng suweldo. \n• Ibawas ang isang araw na suweldo para sa bawat araw ng bakasyon na kinuha.\n• Halimbawa: Kung ang buwanang suweldo ng isang empleyado ay \$1000 at tumagal sila ng 2 araw na bakasyon, ang kalkulasyon ay:\n\n Daily Rate = Buwanang Salary / Working Days in a Month (1000/30 = 33.3)\n\n Net Salary = Monthly Salary − (Bilang ng Mga Araw ng Liwanag × Daily Rate) (1000 – (2*33.3) = 933.4)',
//         DatabaseHelper2.vietnam:
//             'Tính tỷ lệ tiền lương hàng ngày. \n• Khấu trừ một ngày lương cho mỗi ngày nghỉ phép.\n Ví dụ: Nếu lương hàng tháng của một nhân viên là \$1000 và họ nghỉ phép 2 ngày thì cách tính sẽ là:\n\n Tỷ lệ hàng ngày = Lương hàng tháng / Số ngày làm việc trong một tháng (1000/30 = 33,3)\n\n Lương ròng = Lương hàng tháng − (Số ngày nghỉ phép × Tỷ lệ hàng ngày) (1000 - (2*33,3) = 933,4)'
//       },
//       {
//         DatabaseHelper2.english:
//             'Calculate the daily rate of the salary. \n• Deduct the amount for each day of leave taken. \n• Example: If an employee\'s monthly salary is \$2000 and he takes 5 days of leave: \n\n Daily Rate = (Total Working Days in a month / monthly Salary  (2000/26= 76.9) \n\n Net Salary =e monthly Salary - (Number of Leave Days × Daily Rate) (2000-(5*76.9) = 1615.5',
//         DatabaseHelper2.thai:
//             'คำนวณอัตรารายวันของเงินเดือน \n• หักจำนวนเงินสำหรับการลาในแต่ละวัน \n• ตัวอย่าง: หากเงินเดือนของพนักงานคือ \$2000 และเขาลางาน 5 วัน: \n\n อัตรารายวัน = (จำนวนวันทำงานทั้งหมดในหนึ่งเดือน / เงินเดือนรายเดือน (2000/26= 76.9) \n \n เงินเดือนสุทธิ = เงินเดือนรายเดือน - (จำนวนวันลา × อัตรารายวัน) (2000-(5*76.9) = 1615.5',
//         DatabaseHelper2.chinese:
//             '计算每日工资。\n• 扣除每休假一天的金额。\n• 例如：如果一名员工的月薪为 \$2000，他休假 5 天：\n\n 每日工资 = (一个月的总工作天数/月薪 (2000/26= 76.9)) \n\n 净工资 = 月薪 - (休假天数 × 每日工资) (2000-(5*76.9) = 1615.5',
//         DatabaseHelper2.indonesia:
//             'Hitung tingkat gaji harian. \n• Dikurangi jumlah cuti setiap hari yang diambil. \n• Contoh: Jika gaji bulanan seorang karyawan adalah \$2000 dan ia mengambil cuti selama 5 hari: \n\n Tarif Harian = (Total Hari Kerja dalam sebulan / Gaji bulanan (26/2000= 76,9) \n \n Gaji Bersih = Gaji bulanan - (Jumlah Hari Cuti × Tarif Harian) (2000-(5*76,9) = 1615,5',
//         DatabaseHelper2.malay:
//             'Kira kadar harian gaji. \n• Potong amaun untuk setiap hari cuti yang diambil. \n• Contoh: Jika gaji bulanan pekerja ialah \$2000 dan dia mengambil cuti 5 hari: \n\n Kadar Harian = (Jumlah Hari Bekerja dalam sebulan / Gaji bulanan (2000/26= 76.9) \n \n Gaji Bersih = Gaji bulanan - (Bilangan Hari Cuti × Kadar Harian) (2000-(5*76.9) = 1615.5',
//         DatabaseHelper2.filip:
//             'Kalkulahin ang pang-araw-araw na rate ng suweldo. \n• Ibawas ang halaga para sa bawat araw ng bakasyon na kinuha. \n• Halimbawa: Kung ang buwanang suweldo ng isang empleyado ay \$2000 at siya ay tumatagal ng 5 araw na bakasyon: \n\n Daily Rate = (Kabuuang Mga Araw ng Trabaho sa isang buwan / buwanang Salary (2000/26= 76.9) \n \n Netong suweldo = buwanang suweldo - (Bilang ng Araw ng Pag-iwan × Pang-araw-araw na Rate) (2000-(5*76.9) = 1615.5',
//         DatabaseHelper2.vietnam:
//             'Tính tỷ lệ tiền lương hàng ngày. \n• Khấu trừ số tiền cho mỗi ngày nghỉ phép đã thực hiện. \n\Ví dụ: Nếu lương hàng tháng của nhân viên là \$2000 và anh ta nghỉ phép 5 ngày: \n\n Tỷ lệ hàng ngày = (Tổng số ngày làm việc trong một tháng / Lương hàng tháng (2000/26= 76,9) \n \n Lương ròng = Lương hàng tháng - (Số ngày nghỉ phép × Tỷ lệ hàng ngày) (2000-(5*76,9) = 1615,5'
//       },
//       {
//         DatabaseHelper2.english:
//             '\n• Pay employees based on the number of units produced \n• Adjust pay for days of leave taken. \n• Example: If an employee earns \$5 per unit produced and produces 100 units in a week and take 2-day leave: \n\n Weekly Pay = Number of Units Produced × Unit Rate (100+5 = 500) \n\n Daily Rate = (Weekly Pay / Total Working Days in a week) 500/6 = 83.3 \n\n Adjusted Pay = Weekly Pay - (Number of Leave Days × Daily Rate) (500 – (2*83.3) = 333.4)',
//         DatabaseHelper2.thai:
//             '\n• จ่ายเงินพนักงานตามจำนวนหน่วยที่ผลิต \n• ปรับค่าจ้างสำหรับวันที่ลาหยุด \n• ตัวอย่าง: หากพนักงานมีรายได้ \$5 ต่อหน่วยที่ผลิตและผลิตได้ 100 หน่วยในหนึ่งสัปดาห์และลางาน 2 วัน: \n\n ค่าจ้างรายสัปดาห์ = จำนวนหน่วยที่ผลิต × อัตราต่อหน่วย (100+5 = 500) \ n\n อัตรารายวัน = (ค่าจ้างรายสัปดาห์ / จำนวนวันทำงานทั้งหมดในหนึ่งสัปดาห์) 500/6 = 83.3 \n\n ค่าจ้างที่ปรับปรุงแล้ว = ค่าจ้างรายสัปดาห์ - (จำนวนวันลา × อัตรารายวัน) (500 – (2*83.3) = 333.4)',
//         DatabaseHelper2.chinese:
//             '\n• 根据生产的单位数量向员工支付工资 \n• 根据休假天数调整工资。\n• 例如：如果员工每生产一个单位可赚取 \$5，一周生产 100 个单位，并休 2 天假：\n\n 周薪 = 生产单位数量 × 单位工资 (100+5 = 500) \n\n 日工资 = (周薪 / 一周总工作天数) 500/6 = 83.3 \n\n 调整后的工资 = 周薪 - (休假天数 × 日工资) (500 - (2*83.3) = 333.4)',
//         DatabaseHelper2.indonesia:
//             '\n• Membayar karyawan berdasarkan jumlah unit yang diproduksi \n• Menyesuaikan gaji berdasarkan hari cuti yang diambil. \n• Contoh: Jika seorang karyawan memperoleh penghasilan \$5 per unit yang diproduksi dan memproduksi 100 unit dalam seminggu dan mengambil cuti 2 hari: \n\n Gaji Mingguan = Jumlah Unit yang Diproduksi × Harga Unit (100+5 = 500) \ n\n Tarif Harian = (Gaji Mingguan / Total Hari Kerja dalam seminggu) 500/6 = 83,3 \n\n Gaji yang Disesuaikan = Gaji Mingguan - (Jumlah Hari Cuti × Tarif Harian) (500 – (2*83,3) = 333.4)',
//         DatabaseHelper2.malay:
//             '\n• Bayar pekerja berdasarkan bilangan unit yang dikeluarkan \n• Laraskan gaji untuk hari cuti yang diambil. \n• Contoh: Jika pekerja memperoleh \$5 seunit yang dikeluarkan dan menghasilkan 100 unit dalam seminggu dan mengambil cuti 2 hari: \n\n Gaji Mingguan = Bilangan Unit Dihasilkan × Kadar Unit (100+5 = 500) \ n\n Kadar Harian = (Gaji Mingguan / Jumlah Hari Bekerja dalam seminggu) 500/6 = 83.3 \n\n Gaji Dilaraskan = Gaji Mingguan - (Bilangan Hari Cuti × Kadar Harian) (500 – (2*83.3) = 333.4)',
//         DatabaseHelper2.filip:
//             '\n• Magbayad ng mga empleyado batay sa bilang ng mga unit na ginawa \n• Ayusin ang bayad para sa mga araw ng bakasyon na kinuha. \n• Halimbawa: Kung ang isang empleyado ay kumikita ng \$5 bawat yunit na ginawa at gumagawa ng 100 mga yunit sa isang linggo at kumuha ng 2 araw na bakasyon: \n\n Lingguhang Bayad = Bilang ng Mga Yunit na Nagawa × Unit Rate (100+5 = 500) \ n\n Pang-araw-araw na Rate = (Lingguhang Bayad / Kabuuang Mga Araw ng Trabaho sa isang linggo) 500/6 = 83.3 \n\n Isinasaayos na Bayad = Lingguhang Bayad - (Bilang ng Mga Araw ng Bakasyon × Pang-araw-araw na Rate) (500 – (2*83.3) = 333.4)',
//         DatabaseHelper2.vietnam:
//             '\n• Trả lương cho nhân viên dựa trên số lượng sản phẩm được sản xuất \n• Điều chỉnh lương cho những ngày nghỉ phép đã thực hiện. \n Ví dụ: Nếu một nhân viên kiếm được \$5 trên mỗi đơn vị được sản xuất và sản xuất 100 đơn vị trong một tuần và nghỉ phép 2 ngày: \n\n Lương hàng tuần = Số lượng đơn vị được sản xuất × Tỷ lệ đơn vị (100+5 = 500) \ n\n Mức lương hàng ngày = (Trả hàng tuần / Tổng số ngày làm việc trong một tuần) 500/6 = 83,3 \n\n Lương được điều chỉnh = Lương hàng tuần - (Số ngày nghỉ phép × Tỷ lệ hàng ngày) (500 - (2 * 83,3) = 333,4)'
//       },
//       {
//         DatabaseHelper2.english:
//             '\n•Deduct a penalty for late attendance based on company policies. \n• Example: If an employee\'s monthly salary is \$2,000 and penalty for late attendance is \$20 per occurrence, and an employee is late 3 times it. \n\n Total penalty = penalty for late * (totally late / 3) (20 * (9 / 3) = 60) \n\n Total Pay=Monthly Salary - Total penalty (2000 - 60 = 1940)',
//         DatabaseHelper2.thai:
//             '\n•หักค่าปรับสำหรับการมาสายตามนโยบายของบริษัท \n• ตัวอย่าง: หากเงินเดือนของพนักงานคือ \$2,000 และค่าปรับสำหรับการมาสายคือ \$20 ต่อครั้ง และพนักงานมาสาย 3 เท่า \n\n ค่าปรับทั้งหมด = ค่าปรับสำหรับการมาสาย * (มาสายทั้งหมด / 3) (20 * (9 / 3) = 60) \n\n ค่าจ้างทั้งหมด=เงินเดือนรายเดือน - ค่าปรับทั้งหมด (2000 - 60 = 1940)',
//         DatabaseHelper2.chinese:
//             '\n•根据公司政策扣除迟到罚款。\n•示例：如果员工的月薪为 \$2,000，迟到罚款每次为 \$20，而员工迟到次数是迟到次数的 3 倍。\n\n 总罚款 = 迟到罚款 *（迟到次数 / 3）（20 *（9 / 3）= 60）\n\n 总薪酬 = 月薪 - 总罚款（2000 - 60 = 1940）',
//         DatabaseHelper2.indonesia:
//             '\n•Mengurangi penalti atas keterlambatan kehadiran berdasarkan kebijakan perusahaan. \n• Contoh: Jika gaji bulanan seorang karyawan adalah \$2.000 dan denda keterlambatan kehadiran adalah \$20 per kemunculan, dan seorang karyawan terlambat sebanyak 3 kali lipat. \n\n Total penalti = penalti atas keterlambatan * (sangat terlambat / 3) (20 * (9 / 3) = 60) \n\n Total Gaji=Gaji Bulanan - Total penalti (2000 - 60 = 1940)',
//         DatabaseHelper2.malay:
//             '\n•Tolak penalti untuk kehadiran lewat berdasarkan polisi syarikat. \n• Contoh: Jika gaji bulanan pekerja ialah \$2,000 dan penalti untuk kehadiran lewat ialah \$20 setiap kejadian, dan pekerja lewat 3 kali ganda. \n\n Jumlah penalti = penalti untuk lewat * (lewat sepenuhnya / 3) (20 * (9 / 3) = 60) \n\n Jumlah Gaji=Gaji Bulanan - Jumlah penalti (2000 - 60 = 1940)',
//         DatabaseHelper2.filip:
//             '\n•Magbawas ng multa para sa late attendance batay sa mga patakaran ng kumpanya. \n• Halimbawa: Kung ang buwanang suweldo ng isang empleyado ay \$2,000 at ang multa para sa late attendance ay \$20 bawat pangyayari, at ang isang empleyado ay huli ng 3 beses. \n\n Kabuuang parusa = parusa para sa huli * (ganap na huli / 3) (20 * (9 / 3) = 60) \n\n Kabuuang Bayad=Buwanang Salary - Kabuuang parusa (2000 - 60 = 1940)',
//         DatabaseHelper2.vietnam:
//             '\n·Trừ tiền phạt đi học muộn theo chính sách của công ty. \n• Ví dụ: Nếu lương hàng tháng của nhân viên là \$2.000 và bị phạt vì đi muộn là \$20 mỗi lần và nhân viên đi muộn gấp 3 lần. \n\n Tổng số tiền phạt = tiền phạt vì đi muộn * (hoàn toàn muộn / 3) (20 * (9 / 3) = 60) \n\n Tổng số tiền phải trả=Mức lương hàng tháng - Tổng số tiền phạt (2000 - 60 = 1940)'
//       },
//       {
//         DatabaseHelper2.english:
//             '\n• Deduct a fixed amount for each instance of early departure \n• Example: If the early departure deduction is \$15 and an employee leaves early once, deduct \$15 from the monthly salary. He took leave 5 days before the end of office \n\n Total penalty = penalty for early departure * how many time   (15 *5 = 75) \n\n Total Pay=Monthly Salary - Total penalty (2000 -75 = 1925',
//         DatabaseHelper2.thai:
//             '\n• หักจำนวนเงินคงที่สำหรับการออกจากงานก่อนกำหนดแต่ละครั้ง \n• ตัวอย่าง: หากการหักเงินออกจากงานก่อนกำหนดคือ \$15 และลูกจ้างลาออกก่อนกำหนดหนึ่งครั้ง ให้หัก \$15 จากเงินเดือนรายเดือน เขาลา 5 วันก่อนหมดวาระ \n\n ค่าปรับทั้งหมด = ค่าปรับสำหรับการออกจากงานก่อนกำหนด * จำนวนครั้ง (15 *5 = 75) \n\n ค่าแรงทั้งหมด = เงินเดือนรายเดือน - ค่าปรับทั้งหมด (2000 -75 = 1925',
//         DatabaseHelper2.chinese:
//             '\n• 每次早退扣除固定金额 \n• 例如：如果早退扣除额为 \$15，员工早退一次，则从当月工资中扣除 \$15。他在离职前 5 天休假 \n\n 总罚款 = 早退罚款 * 次数 (15 *5 = 75) \n\n 总工资 = 当月工资 - 总罚款 (2000 -75 = 1925)',
//         DatabaseHelper2.indonesia:
//             '\n• Kurangi jumlah tetap untuk setiap kejadian keberangkatan awal \n• Contoh: Jika pengurangan keberangkatan awal adalah \$15 dan seorang karyawan pulang lebih awal satu kali, kurangi \$15 dari gaji bulanan. Dia mengambil cuti 5 hari sebelum akhir jabatan \n\n Total denda = denda keberangkatan awal * berapa kali (15 *5 = 75) \n\n Total Gaji=Gaji Bulanan - Total penalti (2000 -75 = 1925',
//         DatabaseHelper2.malay:
//             '\n• Potong amaun tetap untuk setiap contoh keluar awal \n• Contoh: Jika potongan keluar awal ialah \$15 dan pekerja keluar awal sekali, potong \$15 daripada gaji bulanan. Dia mengambil cuti 5 hari sebelum tamat jawatan \n\n Jumlah penalti = penalti untuk keluar awal * berapa kali (15 *5 = 75) \n\n Jumlah Gaji=Gaji Bulanan - Jumlah penalti (2000 -75 = 1925',
//         DatabaseHelper2.filip:
//             '\n• Magbawas ng nakapirming halaga para sa bawat pagkakataon ng maagang pag-alis \n• Halimbawa: Kung ang bawas sa maagang pag-alis ay \$15 at ang isang empleyado ay umalis nang maaga nang isang beses, ibawas ang \$15 mula sa buwanang suweldo. Nagbakasyon siya 5 araw bago matapos ang opisina \n\n Kabuuang parusa = parusa sa maagang pag-alis * ilang oras (15 *5 = 75) \n\n Kabuuang Bayad=Buwanang Salary - Kabuuang parusa (2000 -75 = 1925',
//         DatabaseHelper2.vietnam:
//             '\n Khấu trừ một số tiền cố định cho mỗi trường hợp đi sớm \n• Ví dụ: Nếu khoản khấu trừ đi sớm là \$15 và nhân viên về sớm một lần, hãy khấu trừ \$15 vào tiền lương hàng tháng. Anh ấy đã nghỉ phép 5 ngày trước khi kết thúc nhiệm vụ \n\n Tổng số tiền phạt = tiền phạt vì về sớm * bao nhiêu lần (15 *5 = 75) \n\n Tổng lương = Lương hàng tháng - Tổng số tiền phạt (2000 -75 = 1925'
//       },
//       {
//         DatabaseHelper2.english:
//             '\n• Deduct a daily rate for each day of unplanned leave. \n• Example: If the employee\'s monthly salary is \$2000 and an employee takes 2 days of unplanned leave, deduct the monthly salary. \n\n Daily Rate = Monthly Salary / Working Days in a Month  (2000/30 = 66.67) \n\n Total penalty = penalty for early departure * how many time (66.67*2 = 133.34) \n\n Total Pay=Monthly Salary - Total penalty (2000 -133.34= 1866.66)',
//         DatabaseHelper2.thai:
//             '\n• หักอัตรารายวันสำหรับการลาโดยไม่ได้วางแผนในแต่ละวัน \n• ตัวอย่าง: หากเงินเดือนของพนักงานคือ \$2000 และพนักงานลางานโดยไม่ได้วางแผนเป็นเวลา 2 วัน ให้หักเงินเดือนออก \n\n อัตรารายวัน = เงินเดือนต่อเดือน / วันทำงานในหนึ่งเดือน (2000/30 = 66.67) \n\n ค่าปรับทั้งหมด = ค่าปรับสำหรับการออกจากงานก่อนกำหนด * กี่ครั้ง (66.67*2 = 133.34) \n\n ค่าจ้างทั้งหมด =เงินเดือนรายเดือน - ค่าปรับทั้งหมด (2000 -133.34= 1866.66)',
//         DatabaseHelper2.chinese:
//             '\n• 每休一天假，扣除日薪。\n• 例如：如果员工的月薪为 \$2000，员工休了 2 天假，则扣除当月工资。\n\n 日薪 = 月薪 / 月工作天数 (2000/30 = 66.67) \n\n 总罚款 = 提早离职罚款 * 多少次 (66.67*2 = 133.34) \n\n 总薪酬 = 月薪 - 总罚款 (2000 -133.34= 1866.66)',
//         DatabaseHelper2.indonesia:
//             '\n• Kurangi tarif harian untuk setiap hari cuti yang tidak direncanakan. \n• Contoh: Jika gaji bulanan karyawan adalah \$2000 dan karyawan mengambil cuti yang tidak direncanakan selama 2 hari, potong gaji bulanan tersebut. \n\n Tarif Harian = Gaji Bulanan / Hari Kerja dalam Sebulan (2000/30 = 66,67) \n\n Total penalti = penalti untuk keberangkatan awal * berapa kali (66,67*2 = 133,34) \n\n Total Gaji =Gaji Bulanan - Total denda (2000 -133.34= 1866.66)',
//         DatabaseHelper2.malay:
//             '\n• Potong kadar harian untuk setiap hari cuti yang tidak dirancang. \n• Contoh: Jika gaji bulanan pekerja ialah \$2000 dan pekerja mengambil cuti tidak dirancang selama 2 hari, tolak gaji bulanan. \n\n Kadar Harian = Gaji Bulanan / Hari Bekerja dalam Sebulan (2000/30 = 66.67) \n\n Jumlah penalti = penalti untuk keluar awal * berapa kali (66.67*2 = 133.34) \n\n Jumlah Gaji =Gaji Bulanan - Jumlah penalti (2000 -133.34= 1866.66)',
//         DatabaseHelper2.filip:
//             '\n• Magbawas ng pang-araw-araw na rate para sa bawat araw ng hindi planadong bakasyon. \n• Halimbawa: Kung ang buwanang suweldo ng empleyado ay \$2000 at ang empleyado ay tumatagal ng 2 araw ng hindi planadong bakasyon, ibawas ang buwanang suweldo. \n\n Pang-araw-araw na Rate = Buwanang Sahod / Mga Araw ng Paggawa sa isang Buwan (2000/30 = 66.67) \n\n Kabuuang parusa = parusa para sa maagang pag-alis * ilang oras (66.67*2 = 133.34) \n\n Kabuuang Bayad =Buwanang suweldo - Kabuuang parusa (2000 -133.34= 1866.66)',
//         DatabaseHelper2.vietnam:
//             '\n• Khấu trừ mức lương hàng ngày cho mỗi ngày nghỉ phép ngoài kế hoạch. \n• Ví dụ: Lương tháng của nhân viên là \$2000, nhân viên nghỉ đột xuất 2 ngày thì trừ lương tháng. \n\n Tỷ lệ hàng ngày = Lương hàng tháng / Số ngày làm việc trong một tháng (2000/30 = 66,67) \n\n Tổng số tiền phạt = tiền phạt vì khởi hành sớm * bao nhiêu lần (66,67 * 2 = 133,34) \n\n Tổng tiền lương =Lương tháng - Tổng tiền phạt (2000 -133,34= 1866,66)'
//       },
//       {
//         DatabaseHelper2.english:
//             '\n• Deduct an hourly rate for each hour of lateness beyond the allowed grace period. \n• Example: If the hourly rate is \$10 and an employee is 2 hours late in a month, deduct \$20 from the monthly salary.',
//         DatabaseHelper2.thai:
//             '\n• หักอัตรารายชั่วโมงสำหรับความล่าช้าแต่ละชั่วโมงที่เลยระยะเวลาผ่อนผันที่อนุญาต \n• ตัวอย่าง: หากอัตรารายชั่วโมงคือ \$10 และพนักงานมาสาย 2 ชั่วโมงในหนึ่งเดือน ให้หัก \$20 จากเงินเดือนรายเดือน',
//         DatabaseHelper2.chinese:
//             '\n• 如果超过允许的宽限期，则每个迟到小时将扣除相应的小时工资。\n• 例如：如果小时工资为 \$10，而某员工在一个月内迟到 2 小时，则从当月工资中扣除 \$20。',
//         DatabaseHelper2.indonesia:
//             '\n• Kurangi tarif per jam untuk setiap jam keterlambatan di luar masa tenggang yang diperbolehkan. \n• Contoh: Jika tarif per jam adalah \$10 dan seorang karyawan terlambat 2 jam dalam sebulan, kurangi \$20 dari gaji bulanan.',
//         DatabaseHelper2.malay:
//             '\n• Potong kadar setiap jam untuk setiap jam kelewatan melebihi tempoh tangguh yang dibenarkan. \n• Contoh: Jika kadar setiap jam ialah \$10 dan pekerja lewat 2 jam dalam sebulan, tolak \$20 daripada gaji bulanan.',
//         DatabaseHelper2.filip:
//             '\n• Magbawas ng oras-oras na rate para sa bawat oras ng pagkahuli na lampas sa pinapayagang palugit. \n• Halimbawa: Kung ang oras-oras na rate ay \$10 at ang isang empleyado ay 2 oras na huli sa isang buwan, ibawas ang \$20 mula sa buwanang suweldo.',
//         DatabaseHelper2.vietnam:
//             '\n• Trừ mức tính theo giờ cho mỗi giờ đi trễ vượt quá thời gian gia hạn cho phép. \n• Ví dụ: Nếu mức lương theo giờ là \$10 và nhân viên đi trễ 2 giờ trong một tháng, hãy khấu trừ \$20 vào tiền lương hàng tháng.'
//       },
//       {
//         DatabaseHelper2.english:
//             '\n• Implement a no-tolerance policy for excessive lateness, leading to a fixed deduction. \n•  Example: If an employee exceeds a total of 10 hours of lateness in a month, deduct \$150 as a fixed penalty \n\n Total penalty = penalty for lateness over 10 hours  (150) \n\n Total Pay=Monthly Salary - Total penalty (2000 -150= 1850)',
//         DatabaseHelper2.thai:
//             '\n• ใช้นโยบายไม่ยอมรับความล่าช้ามากเกินไป ซึ่งนำไปสู่การหักเงินคงที่ \n• ตัวอย่าง: หากพนักงานมาสายเกิน 10 ชั่วโมงในหนึ่งเดือน ให้หัก \$150 เป็นค่าปรับคงที่ \n\n ค่าปรับทั้งหมด = ค่าปรับสำหรับการมาสายเกิน 10 ชั่วโมง (150) \n\n ค่าจ้างทั้งหมด= เงินเดือนรายเดือน - ค่าปรับทั้งหมด (2000 -150= 1850)',
//         DatabaseHelper2.chinese:
//             '\n• 对过度迟到采取零容忍政策，并会扣除固定金额。\n• 例如：如果员工在一个月内迟到的时间总计超过 10 小时，则扣除 \$150 作为固定罚款\n\n 总罚款 = 迟到 10 小时以上的罚款（150）\n\n 总工资 = 月薪 - 总罚款（2000 -150 = 1850）',
//         DatabaseHelper2.indonesia:
//             '\n• Menerapkan kebijakan tidak ada toleransi terhadap keterlambatan yang berlebihan, sehingga menghasilkan pemotongan tetap. \n• Contoh: Jika seorang karyawan melebihi total keterlambatan 10 jam dalam sebulan, kurangi \$150 sebagai denda tetap \n\n Total denda = denda atas keterlambatan lebih dari 10 jam (150) \n\n Total Gaji= Gaji Bulanan - Total denda (2000 -150= 1850)',
//         DatabaseHelper2.malay:
//             '\n• Laksanakan dasar tanpa toleransi untuk kelewatan yang berlebihan, yang membawa kepada potongan tetap. \n• Contoh: Jika pekerja melebihi jumlah 10 jam kelewatan dalam sebulan, tolak \$150 sebagai penalti tetap \n\n Jumlah penalti = penalti untuk kelewatan melebihi 10 jam (150) \n\n Jumlah Gaji= Gaji Bulanan - Jumlah penalti (2000 -150= 1850)',
//         DatabaseHelper2.filip:
//             '\n• Magpatupad ng no-tolerance policy para sa labis na pagkahuli, na humahantong sa isang nakapirming kaltas. \n• Halimbawa: Kung ang isang empleyado ay lumampas sa kabuuang 10 oras ng pagkahuli sa isang buwan, ibabawas ang \$150 bilang isang nakapirming parusa \n\n Kabuuang parusa = parusa para sa pagkahuli ng higit sa 10 oras (150) \n\n Kabuuang Bayad= Buwanang suweldo - Kabuuang parusa (2000 -150= 1850)',
//         DatabaseHelper2.vietnam:
//             '\n• Thực hiện chính sách không khoan nhượng đối với việc đi trễ quá mức, dẫn đến bị trừ điểm cố định. \n Ví dụ: Nếu một nhân viên đi trễ tổng cộng hơn 10 giờ trong một tháng, hãy khấu trừ \$150 như một khoản phạt cố định \n\n Tổng số tiền phạt = tiền phạt vì đi trễ hơn 10 giờ (150) \n\n Tổng số tiền phải trả= Lương tháng - Tổng tiền phạt (2000 -150= 1850)'
//       },
//       {
//         DatabaseHelper2.english:
//             '\n• Apply an incremental penalty for repeated instances of lateness within a specified period.\n \n• Example: Deduct \$10 for the first occurrence, \$20 for the second, and \$30 for the third and subsequent instances within a month.',
//         DatabaseHelper2.thai:
//             '\n• ใช้บทลงโทษเพิ่มเติมสำหรับกรณีความล่าช้าที่เกิดขึ้นซ้ำๆ ภายในระยะเวลาที่กำหนด\n \n• ตัวอย่าง: หัก \$10 สำหรับครั้งแรก \$20 สำหรับครั้งที่สอง และ \$30 สำหรับอินสแตนซ์ที่สามและครั้งต่อๆ ไปภายในหนึ่งเดือน .',
//         DatabaseHelper2.chinese:
//             '\n• 对指定期限内多次迟到的情况施加增量罚款。\n \n• 例如：一个月内第一次发生扣除\$10，第二次扣除\$20，第三次及后续发生扣除\$30。',
//         DatabaseHelper2.indonesia:
//             '\n• Terapkan penalti tambahan untuk keterlambatan yang berulang dalam jangka waktu tertentu.\n \n• Contoh: Kurangi \$10 untuk kejadian pertama, \$20 untuk kejadian kedua, dan \$30 untuk kejadian ketiga dan berikutnya dalam satu bulan .',
//         DatabaseHelper2.malay:
//             '\n• Gunakan penalti tambahan untuk kejadian kelewatan berulang dalam tempoh tertentu.\n \n• Contoh: Potong \$10 untuk kejadian pertama, \$20 untuk kejadian kedua dan \$30 untuk kejadian ketiga dan seterusnya dalam masa sebulan .',
//         DatabaseHelper2.filip:
//             '\n• Maglapat ng incremental na parusa para sa mga paulit-ulit na pagkakataon ng pagkahuli sa loob ng tinukoy na panahon.\n \n• Halimbawa: Ibawas ang \$10 para sa unang paglitaw, \$20 para sa pangalawa, at \$30 para sa ikatlo at kasunod na mga pagkakataon sa loob ng isang buwan .',
//         DatabaseHelper2.vietnam:
//             '\n• Áp dụng hình phạt tăng dần đối với những trường hợp đi trễ nhiều lần trong một khoảng thời gian xác định.\n \n• Ví dụ: Trừ \$10 cho lần xảy ra đầu tiên, \$20 cho lần thứ hai và \$30 cho lần thứ ba và các lần tiếp theo trong vòng một tháng .'
//       },
//       {
//         DatabaseHelper2.english:
//             ' \n\n• Apply different lateness deductions based on the employee\'s shift.\n\n• Example: Deduct \$15 for lateness during the morning shift and \$10 for the evening shift.',
//         DatabaseHelper2.thai:
//             '\n\n• ใช้การหักค่าล่วงเวลาที่แตกต่างกันไปตามกะของพนักงาน\n\n• ตัวอย่าง: หัก \$15 สำหรับการมาสายระหว่างกะเช้า และ \$10 สำหรับกะเย็น',
//         DatabaseHelper2.chinese:
//             '\n\n• 根据员工的班次应用不同的迟到扣除额。\n\n• 例如：早班迟到扣除 \$15，晚班迟到扣除 \$10。',
//         DatabaseHelper2.indonesia:
//             '\n\n• Menerapkan pemotongan keterlambatan yang berbeda berdasarkan shift karyawan.\n\n• Contoh: Mengurangi \$15 untuk keterlambatan pada shift pagi dan \$10 untuk shift malam.',
//         DatabaseHelper2.malay:
//             '\n\n• Gunakan potongan kelewatan yang berbeza berdasarkan syif pekerja.\n\n• Contoh: Potong \$15 untuk kelewatan semasa syif pagi dan \$10 untuk syif petang.',
//         DatabaseHelper2.filip:
//             '\n\n• Mag-apply ng iba\'t ibang deduction sa lateness batay sa shift ng empleyado.\n\n• Halimbawa: Ibawas ang \$15 para sa lateness sa morning shift at \$10 para sa evening shift.',
//         DatabaseHelper2.vietnam:
//             '\n\n• Áp dụng các khoản khấu trừ đi trễ khác nhau dựa trên ca làm việc của nhân viên.\n\n• Ví dụ: Khấu trừ \$15 cho việc đi trễ trong ca sáng và \$10 cho ca tối.'
//       },
//       {
//         DatabaseHelper2.english:
//             'Determine a monthly salary covering standard working hours \n• Pay a bonus for overtime hours worked \n• Example:  If an employee\'s monthly salary is \$2,000 and they work 20 hours of overtime \n\n Total Monthly Hour = Total working day * Standard Hour  ((26*8) = 224) \n\n Overtime = Overtime Hours × (Monthly Salary / Total Hours) x 1.5 ## (20 * (2000/224) * 1.5 = 267.3 ) = 1615.5 \n\n Total Pay=Monthly Salary + Overtime Bonus (2000 + 267.3 = 2267.3 ))',
//         DatabaseHelper2.thai:
//             'กำหนดเงินเดือนรายเดือนที่ครอบคลุมชั่วโมงทำงานมาตรฐาน \n• จ่ายโบนัสสำหรับชั่วโมงทำงานล่วงเวลา \n• ตัวอย่าง: หากเงินเดือนของพนักงานคือ \$2,000 และพวกเขาทำงานล่วงเวลา 20 ชั่วโมง \n\n ชั่วโมงรายเดือนทั้งหมด = รวม วันทำงาน * ชั่วโมงมาตรฐาน ((26*8) = 224) \n\n ค่าล่วงเวลา = ชั่วโมงล่วงเวลา × (เงินเดือนรายเดือน / ชั่วโมงรวม) x 1.5 ## (20 * (2000/224) * 1.5 = 267.3 ) = 1615.5 \ n\n ค่าจ้างทั้งหมด=เงินเดือนรายเดือน + โบนัสล่วงเวลา (2000 + 267.3 = 2267.3 ))',
//         DatabaseHelper2.chinese:
//             '确定涵盖标准工作时间的月薪 \n• 支付加班奖金 \n• 例如：如果员工的月薪为 \$2,000，并且他们加班 20 小时 \n\n 每月总小时数 = 总工作日 * 标准小时数 ((26*8) = 224) \n\n 加班时间 = 加班时间 × (月薪 / 总小时数) x 1.5 ## (20 * (2000/224) * 1.5 = 267.3 ) = 1615.5 \n\n 总薪酬=月薪 + 加班奖金 (2000 + 267.3 = 2267.3 ))',
//         DatabaseHelper2.indonesia:
//             'Tentukan gaji bulanan yang mencakup jam kerja standar \n• Membayar bonus untuk jam kerja lembur \n• Contoh: Jika gaji bulanan seorang karyawan adalah \$2.000 dan mereka bekerja lembur 20 jam \n\n Total Jam Bulanan = Total hari kerja * Jam Standar ((26*8) = 224) \n\n Lembur = Jam Lembur × (Gaji Bulanan / Total Jam) x 1,5 ## (20 * (2000/224) * 1,5 = 267,3 ) = 1615,5 \ n\n Total Gaji=Gaji Bulanan + Bonus Lembur (2000 + 267,3 = 2267,3 ))',
//         DatabaseHelper2.malay:
//             'Tentukan gaji bulanan meliputi waktu kerja standard \n• Bayar bonus untuk jam kerja lebih masa \n• Contoh: Jika gaji bulanan pekerja ialah \$2,000 dan mereka bekerja lebih masa 20 jam \n\n Jumlah Jam Bulanan = Jumlah hari bekerja * Waktu Standard ((26*8) = 224) \n\n Lebih Masa = Waktu Lebih Masa × (Gaji Bulanan / Jumlah Jam) x 1.5 ## (20 * (2000/224) * 1.5 = 267.3 ) = 1615.5 \ n\n Jumlah Gaji=Gaji Bulanan + Bonus Lebih Masa (2000 + 267.3 = 2267.3 ))',
//         DatabaseHelper2.filip:
//             'Tukuyin ang buwanang suweldo na sumasaklaw sa karaniwang mga oras ng pagtatrabaho \n• Magbayad ng bonus para sa mga oras ng overtime na nagtrabaho \n• Halimbawa: Kung ang buwanang suweldo ng isang empleyado ay \$2,000 at nagtatrabaho sila ng 20 oras ng overtime \n\n Kabuuang Buwanang Oras = Kabuuan araw ng pagtatrabaho * Standard Hour ((26*8) = 224) \n\n Overtime = Overtime Hours × (Buwanang Salary / Total Hours) x 1.5 ## (20 * (2000/224) * 1.5 = 267.3 ) = 1615.5 \ n\n Kabuuang Bayad=Buwanang Salary + Overtime Bonus (2000 + 267.3 = 2267.3 ))',
//         DatabaseHelper2.vietnam:
//             'Xác định mức lương hàng tháng bao gồm số giờ làm việc tiêu chuẩn \n^ Trả tiền thưởng cho số giờ làm thêm \n^ Ví dụ: Nếu lương hàng tháng của nhân viên là \$2.000 và họ làm thêm 20 giờ \n\n Tổng số giờ hàng tháng = Tổng cộng ngày làm việc * Giờ tiêu chuẩn ((26*8) = 224) \n\n Làm thêm giờ = Số giờ làm thêm × (Lương hàng tháng / Tổng số giờ) x 1,5 ## (20 * (2000/224) * 1,5 = 267,3 ) = 1615,5 \ n\n Tổng lương = Lương hàng tháng + Tiền thưởng làm thêm giờ (2000 + 267,3 = 2267,3 ))'
//       },
//       {
//         DatabaseHelper2.english:
//             'Example: If an employee doesn\'t show up for work for 1 day without informing and their daily salary is \$120, the deduction would be 1 * \$120 = \$120.',
//         DatabaseHelper2.thai:
//             'ตัวอย่าง: หากพนักงานไม่มาทำงานเป็นเวลา 1 วันโดยไม่แจ้งให้ทราบและเงินเดือนประจำวันของพวกเขาคือ \$120 การหักเงินจะเป็น 1 * \$120 = \$120',
//         DatabaseHelper2.chinese:
//             '例如：如果员工未通知就未上班 1 天，其日薪为 120 美元，则扣除金额为 1 * 120 美元 = 120 美元。',
//         DatabaseHelper2.indonesia:
//             'Contoh: Jika seorang karyawan tidak masuk kerja selama 1 hari tanpa memberi tahu dan gaji hariannya adalah \$120, maka pengurangannya adalah 1 * \$120 = \$120.',
//         DatabaseHelper2.malay:
//             'Contoh: Jika pekerja tidak hadir bekerja selama 1 hari tanpa memaklumkan dan gaji harian mereka ialah \$120, potongan ialah 1 * \$120 = \$120.',
//         DatabaseHelper2.filip:
//             'Halimbawa: Kung ang isang empleyado ay hindi pumasok sa trabaho sa loob ng 1 araw nang hindi nagpapaalam at ang kanilang pang-araw-araw na suweldo ay \$120, ang bawas ay magiging 1 * \$120 = \$120.',
//         DatabaseHelper2.vietnam:
//             'Ví dụ: Nếu một nhân viên không đến làm việc trong 1 ngày mà không thông báo và mức lương hàng ngày của họ là \$120, khoản khấu trừ sẽ là 1 * \$120 = \$120.'
//       },
//       {
//         DatabaseHelper2.english:
//             'Example: If an employee takes 3 extra days of leave beyond their approved leave duration and their daily salary is \$80, the deduction would be 3 * \$80 = \$240.',
//         DatabaseHelper2.thai:
//             'ตัวอย่าง: หากพนักงานใช้เวลาลาเพิ่มเติม 3 วันเกินกว่าระยะเวลาการลาที่ได้รับอนุมัติ และเงินเดือนรายวันของพวกเขาคือ \$80 การหักเงินจะเป็น 3 * \$80 = \$240',
//         DatabaseHelper2.chinese:
//             '示例：如果员工在批准的休假期限之外额外休假 3 天，并且其每日工资为 80 美元，则扣除额为 3 * 80 美元 = 240 美元。',
//         DatabaseHelper2.indonesia:
//             'Contoh: Jika seorang karyawan mengambil cuti tambahan 3 hari di luar durasi cuti yang disetujui dan gaji hariannya adalah \$80, maka pengurangannya adalah 3 * \$80 = \$240.',
//         DatabaseHelper2.malay:
//             'Contoh: Jika pekerja mengambil 3 hari tambahan cuti melebihi tempoh cuti yang diluluskan dan gaji harian mereka ialah \$80, potongannya ialah 3 * \$80 = \$240.',
//         DatabaseHelper2.filip:
//             'Halimbawa: Kung ang isang empleyado ay kukuha ng 3 karagdagang araw ng bakasyon na lampas sa kanilang naaprubahang tagal ng bakasyon at ang kanilang pang-araw-araw na suweldo ay \$80, ang bawas ay magiging 3 * \$80 = \$240.',
//         DatabaseHelper2.vietnam:
//             'Ví dụ: Nếu một nhân viên nghỉ phép thêm 3 ngày ngoài thời gian nghỉ phép đã được phê duyệt và mức lương hàng ngày của họ là \$80, khoản khấu trừ sẽ là 3 * \$80 = \$240.'
//       },
//       {
//         DatabaseHelper2.english:
//             'Example: If an employee takes 2 days of leave without pay and their daily salary is \$150, the deduction would be 2 * \$150 = \$300.',
//         DatabaseHelper2.thai:
//             'ตัวอย่าง: หากพนักงานลางาน 2 วันโดยไม่ได้รับค่าจ้างและเงินเดือนรายวันคือ \$150 การหักเงินจะเป็น 2 * \$150 = \$300',
//         DatabaseHelper2.chinese:
//             '例如：如果员工休 2 天无薪假，其每日工资为 150 美元，则扣除额为 2 * 150 美元 = 300 美元。',
//         DatabaseHelper2.indonesia:
//             'Contoh: Jika seorang karyawan mengambil cuti selama 2 hari tanpa dibayar dan gaji hariannya adalah \$150, maka pengurangannya adalah 2 * \$150 = \$300.',
//         DatabaseHelper2.malay:
//             'Contoh: Jika pekerja mengambil cuti 2 hari tanpa gaji dan gaji harian mereka ialah \$150, potongannya ialah 2 * \$150 = \$300.',
//         DatabaseHelper2.filip:
//             'Halimbawa: Kung ang isang empleyado ay tumagal ng 2 araw na bakasyon nang walang bayad at ang kanilang pang-araw-araw na suweldo ay \$150, ang bawas ay magiging 2 * \$150 = \$300.',
//         DatabaseHelper2.vietnam:
//             'Ví dụ: Nếu một nhân viên nghỉ phép 2 ngày không lương và mức lương hàng ngày của họ là \$150, khoản khấu trừ sẽ là 2 * \$150 = \$300.'
//       },
//     ];
//     for (var row in rows) {
//       await insert(row);
//     }
//   }
// }
