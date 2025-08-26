package com.grozziie.printer;


import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.Phaser;

public class LanguageFile {

    private final Map<String, String> bluetoothDeviceTextMap;
    private final Map<String, String> confirmationMap;
    private final Map<String, String> confirmationMessageMap;
    private final Map<String, String> confirmationOkMap;
    private final Map<String, String> confirmationNoMap;
    private final Map<String, String> refreshingMap;
    private final Map<String, String> refreshingMessageMap;
    private final Map<String, String> failedMap;
    private final Map<String, String> failedMessageMap;
    private final Map<String, String> connectedMap;
    private final Map<String, String> printPreviewMap;
    private final Map<String, String> printerMap;
    private final Map<String, String> notConnectedMap;
    private final Map<String, String> printCopyMap;
    private final Map<String, String> printCopyMinMessageMap;
    private final Map<String, String> printDensityMap;
    private final Map<String, String> printSpeedMap;
    private final Map<String, String> printSpeedMinMap;
    private final Map<String, String> printSpeedMaxMap;
    private final Map<String, String> constractMap;
    private final Map<String, String> printMap;
    private final Map<String, String> printFailedMap;
    private final Map<String, String> printFailedMessageMap;
    private final Map<String, String> printFailedMessage2Map;
    private final Map<String, String> selectMap;
    private final Map<String, String> cancelMap;
    private final Map<String, String> printsetup;
    private final Map<String, String> print_preview;
    private final Map<String, String> sync_Map;
    private final Map<String, String> sync_Map_Message;
    private final Map<String, String> bluetooth_Map;
    private final Map<String, String> done_map;
    private final Map<String, String> no_printer_Map;
    private final Map<String, String> not_now_Map;
    private final Map<String, String> right_now_Map;
    private final Map<String, String> bluetooth_is_openMap;
    private final Map<String, String> permission_denied_openMap;
    private final Map<String, String> sending_data;
    private final Map<String, String> print_out_Map;
    private final Map<String, String> data_sendingMap;
    private final Map<String, String> cannot_printNowgMap;
    private final Map<String, String> colorEffetNowgMap;

    private final Map<String, String> warning_printNowgMap;
    private final Map<String, String> cannotprint_printNowgMap;
    private final Map<String, String> ok_printNowgMap;
    private final Map<String, String> noprinterFound_Map;

    private final Map<String, String> PrintCnvertMap;
    private final Map<String, String> PrintCnvertDetailsMap;

    private final Map<String, String> dotprinteraspectrationMap;
    private final Map<String, String> dotconnectedPrinterMap;
    private final Map<String, String> dotprinterdensityMap;
    private final Map<String, String> dotprinterclearityMap;
    private final Map<String, String> dotprintercopiesMap;
    private final Map<String, String> dotprinterPositionRightMap;
    private final Map<String, String> dotprinterPositionDownMap;
    private final Map<String, String> singledirectionMap;
    private final Map<String, String> doubleDirection;
    private final Map<String, String> errorCopyMessage;
    private final Map<String, String> connectedViaMap;
    private final Map<String, String> failedAgainSocket;
    private final Map<String, String> socketConnected;
    private final Map<String, String> failedsocketConnected;
    private final Map<String, String> pairedbutnotconnectedMap;
    private final Map<String, String> couldnotgetMap;
    private final Map<String, String> directionMap;
    private final Map<String, String> connectMap;
    private final Map<String, String> nopaperavailableMap;
    private final Map<String, String> notprintingMap;
    private final Map<String, String> connectingMap;
    private final Map<String, String> waitingforsometimeMap;
    private final Map<String, String> selectPaperMap;
    public LanguageFile() {
        selectPaperMap=new HashMap<>();
        waitingforsometimeMap=new HashMap<>();
        connectingMap=new HashMap<>();
        notprintingMap=new HashMap<>();
        nopaperavailableMap=new HashMap<>();
        connectMap=new HashMap<>();
        directionMap=new HashMap<>();
        couldnotgetMap=new HashMap<>();
        pairedbutnotconnectedMap=new HashMap<>();
        failedsocketConnected=new HashMap<>();
        socketConnected=new HashMap<>();
        failedAgainSocket=new HashMap<>();
        connectedViaMap=new HashMap<>();
        errorCopyMessage=new HashMap<>();
        doubleDirection=new HashMap<>();
        singledirectionMap = new HashMap<>();
        colorEffetNowgMap=new HashMap<>();
        bluetoothDeviceTextMap = new HashMap<>();
        confirmationMap = new HashMap<>();
        confirmationMessageMap = new HashMap<>();
        confirmationOkMap = new HashMap<>();
        confirmationNoMap = new HashMap<>();
        refreshingMap = new HashMap<>();
        refreshingMessageMap = new HashMap<>();
        failedMap = new HashMap<>();
        failedMessageMap = new HashMap<>();
        connectedMap = new HashMap<>();
        printPreviewMap = new HashMap<>();
        printerMap = new HashMap<>();
        notConnectedMap = new HashMap<>();
        printCopyMap = new HashMap<>();
        printCopyMinMessageMap = new HashMap<>();
        printDensityMap = new HashMap<>();
        printSpeedMap = new HashMap<>();
        printSpeedMinMap = new HashMap<>();
        printSpeedMaxMap = new HashMap<>();
        constractMap = new HashMap<>();
        printMap = new HashMap<>();
        printFailedMap = new HashMap<>();
        printFailedMessageMap = new HashMap<>();
        printFailedMessage2Map = new HashMap<>();
        selectMap = new HashMap<>();
        cancelMap = new HashMap<>();
        printsetup =new HashMap<>();
        print_preview =new HashMap<>();
        sync_Map =new HashMap<>();
        sync_Map_Message=new HashMap<>();
        bluetooth_Map=new HashMap<>();
        done_map=new HashMap<>();
        no_printer_Map=new HashMap<>();
        not_now_Map=new HashMap<>();
        right_now_Map=new HashMap<>();
        bluetooth_is_openMap=new HashMap<>();
        permission_denied_openMap=new HashMap<>();
        sending_data=new HashMap<>();
        print_out_Map=new HashMap<>();
        data_sendingMap=new HashMap<>();
        cannot_printNowgMap=new HashMap<>();
        warning_printNowgMap= new HashMap<>();
        cannotprint_printNowgMap=new HashMap<>();
        ok_printNowgMap = new HashMap<>();
        noprinterFound_Map = new HashMap<>();
        PrintCnvertMap=new HashMap<>();
        PrintCnvertDetailsMap=new HashMap<>();

        dotprinteraspectrationMap=new HashMap<>();

        dotconnectedPrinterMap=new HashMap<>();

        dotprinterdensityMap=new HashMap<>();
        dotprinterclearityMap=new HashMap<>();
        dotprintercopiesMap=new HashMap<>();
        dotprinterPositionRightMap=new HashMap<>();
        dotprinterPositionDownMap=new HashMap<>();
        initializeMaps();
    }
    /*
      printsetup.put("en-US", "Print Setup");
            printsetup.put("id-ID", "");
            printsetup.put("ms-MY", "");
            printsetup.put("vi-VN", "");
            printsetup.put("fil-PH", "");
            printsetup.put("th-TH", "");
            printsetup.put("zh-CN", "");
     */
    private void initializeMaps() {
        // Bluetooth Device
        bluetoothDeviceTextMap.put("en-US", "Bluetooth Device");
        bluetoothDeviceTextMap.put("id-ID", "Perangkat Bluetooth");
        bluetoothDeviceTextMap.put("ms-MY", "Peranti Bluetooth");
        bluetoothDeviceTextMap.put("vi-VN", "Thiết bị Bluetooth");
        bluetoothDeviceTextMap.put("fil-PH", "Bluetooth Device");
        bluetoothDeviceTextMap.put("th-TH", "อุปกรณ์บลูทูธ");
        bluetoothDeviceTextMap.put("zh-CN", "蓝牙设备");

        // Confirmation
        confirmationMap.put("en-US", "Confirmation");
        confirmationMap.put("id-ID", "Konfirmasi");
        confirmationMap.put("ms-MY", "Pengesahan");
        confirmationMap.put("vi-VN", "Xác nhận");
        confirmationMap.put("fil-PH", "Kumpirmasyon");
        confirmationMap.put("th-TH", "การยืนยัน");
        confirmationMap.put("zh-CN", "确认");

        //print setup
        printsetup.put("en-US", "Print Setup");
        printsetup.put("id-ID", "Pengaturan Cetak");
        printsetup.put("ms-MY", "Persediaan Cetak");
        printsetup.put("vi-VN", "Cài đặt máy in");
        printsetup.put("fil-PH", "Pag-setup ng Print");
        printsetup.put("th-TH", "การตั้งค่าการพิมพ์");
        printsetup.put("zh-CN", "打印设置");
        //print preview
        print_preview.put("en-US", "Print Preview");
        print_preview.put("id-ID", "Pratinjau Print");
        print_preview.put("ms-MY", "Pratonton Cetak");
        print_preview.put("vi-VN", "Xem thử bản in");
        print_preview.put("fil-PH", "Print Preview");
        print_preview.put("th-TH", "ตัวอย่างก่อนพิมพ์");
        print_preview.put("zh-CN", "打印预览");

        //printter
        printerMap.put("en-US", "Printer");
        printerMap.put("id-ID", "Pencetak");
        printerMap.put("ms-MY", "Mesin pencetak");
        printerMap.put("vi-VN", "Máy in");
        printerMap.put("fil-PH", "Printer");
        printerMap.put("th-TH", "เครื่องพิมพ์");
        printerMap.put("zh-CN", "打印机");
        //not connected

        notConnectedMap.put("en-US", "Not Connected");
        notConnectedMap.put("id-ID", "Tidak terhubung");
        notConnectedMap.put("ms-MY", "Tidak Bersambung");
        notConnectedMap.put("vi-VN",  "Không kết nối");
        notConnectedMap.put("fil-PH", "Not Connected");
        notConnectedMap.put("th-TH","ไม่ได้เชื่อมต่อ");
        notConnectedMap.put("zh-CN", "未连接");
        //connected

        connectedMap.put("en-US", "Connected");
        connectedMap.put("id-ID", "Terhubung");
        connectedMap.put("ms-MY", "Bersambung");
        connectedMap.put("vi-VN", "Đã kết nối");
        connectedMap.put("fil-PH", "Nakakonekta");
        connectedMap.put("th-TH", "เชื่อมต่อแล้ว");
        connectedMap.put("zh-CN", "已连接");
        //print_copy
        printCopyMap.put("en-US", "Print Copy");
        printCopyMap.put("id-ID", "Cetak Salinan");
        printCopyMap.put("ms-MY", "Salinan Cetak");
        printCopyMap.put("vi-VN", "In bản sao");
        printCopyMap.put("fil-PH",  "Print Copy");
        printCopyMap.put("th-TH",  "พิมพ์สำเนา");
        printCopyMap.put("zh-CN", "打印副本");
        //print copy min
        printCopyMinMessageMap.put("en-US","1 minimum copy ammount.");
        printCopyMinMessageMap.put("id-ID", "1 jumlah salinan minimum.");
        printCopyMinMessageMap.put("ms-MY",  "1 jumlah salinan minimum.");
        printCopyMinMessageMap.put("vi-VN", "Số lượng bản sao tối thiểu 1.");
        printCopyMinMessageMap.put("fil-PH",  "1 minimum na halaga ng kopya.");
        printCopyMinMessageMap.put("th-TH",   "จำนวนสำเนาขั้นต่ำ 1 ชุด");
        printCopyMinMessageMap.put("zh-CN", "最低复印数量为 1。");

        //density
        printDensityMap.put("en-US","Print Density");
        printDensityMap.put("id-ID", "Kepadatan Cetak");
        printDensityMap.put("ms-MY",   "Ketumpatan Cetakan");
        printDensityMap.put("vi-VN", "Mật độ in");
        printDensityMap.put("fil-PH", "Densidad ng Print");
        printDensityMap.put("th-TH",  "ความหนาแน่นของการพิมพ์");
        printDensityMap.put("zh-CN", "打印浓度");


        //print speed
        printSpeedMap.put("en-US","Print Speed");
        printSpeedMap.put("id-ID",  "Kecepatan Cetak");
        printSpeedMap.put("ms-MY",  "Kelajuan Cetak");
        printSpeedMap.put("vi-VN", "Tốc độ in");
        printSpeedMap.put("fil-PH", "Bilis ng Pag-print");
        printSpeedMap.put("th-TH",  "ความเร็วในการพิมพ์");
        printSpeedMap.put("zh-CN", "打印速度");

        //min speed
        printSpeedMinMap.put("en-US","1 minimum  speed.");
        printSpeedMinMap.put("id-ID",  "1 kecepatan minimal.");
        printSpeedMinMap.put("ms-MY",  "1 kelajuan minimum.");
        printSpeedMinMap.put("vi-VN", "1 tốc độ tối thiểu");
        printSpeedMinMap.put("fil-PH", "1 pinakamababang bilis.");
        printSpeedMinMap.put("th-TH", "1 ความเร็วขั้นต่ำ");
        printSpeedMinMap.put("zh-CN", "1 最小速度");
        //max speed
        printSpeedMaxMap.put("en-US","6 Max speed.");
        printSpeedMaxMap.put("id-ID", "6 Kecepatan maksimal.");
        printSpeedMaxMap.put("ms-MY", "6 Kelajuan maksimum.");
        printSpeedMaxMap.put("vi-VN",  "6 Tốc độ tối đa.");
        printSpeedMaxMap.put("fil-PH", "6 Max na bilis.");
        printSpeedMaxMap.put("th-TH",  "6 ความเร็วสูงสุด");
        printSpeedMaxMap.put("zh-CN", "6 最大速度");
        //constarct
        constractMap.put("en-US","Contrast");
        constractMap.put("id-ID", "Kontras");
        constractMap.put("ms-MY", "Berbeza");
        constractMap.put("vi-VN",  "Sự tương phản");
        constractMap.put("fil-PH","Contrast");
        constractMap.put("th-TH", "ตัดกัน");
        constractMap.put("zh-CN", " 对比度");

        //print

        printMap.put("en-US","Print");
        printMap.put("id-ID",  "Mencetak");
        printMap.put("ms-MY","Cetak");
        printMap.put("vi-VN", "In");
        printMap.put("fil-PH","Print");
        printMap.put("th-TH","พิมพ์");
        printMap.put("zh-CN", "打印");
        //sync
        sync_Map.put("en-US","Sync Bluetooth Devices");
        sync_Map.put("id-ID",  "Sinkronkan Perangkat Bluetooth");
        sync_Map.put("ms-MY","Segerakkan Peranti Bluetooth");
        sync_Map.put("vi-VN", "Đồng bộ hóa thiết bị Bluetooth");
        sync_Map.put("fil-PH","I-sync ang Mga Bluetooth Device");
        sync_Map.put("th-TH","ซิงค์อุปกรณ์บลูทูธ");
        sync_Map.put("zh-CN", "同步蓝牙设备");
        //sync message
        sync_Map_Message.put("en-US","Bluetooth is turn on. We are sync all devices.");
        sync_Map_Message.put("id-ID",  "Bluetooth menyala. Kami menyinkronkan semua perangkat.");
        sync_Map_Message.put("ms-MY","Bluetooth dihidupkan. Kami menyegerakkan semua peranti.");
        sync_Map_Message.put("vi-VN", "Bluetooth được bật. Chúng tôi đang đồng bộ hóa tất cả các thiết bị.");
        sync_Map_Message.put("fil-PH","Naka-on ang Bluetooth. Sini-sync namin ang lahat ng device.");
        sync_Map_Message.put("th-TH","บลูทูธเปิดอยู่ เราซิงค์อุปกรณ์ทั้งหมด");
        sync_Map_Message.put("zh-CN", "蓝牙已打开。我们正在同步所有设备。");

        //bluetooth map
        bluetooth_Map.put("en-US","Bluetooth is not enabled");
        bluetooth_Map.put("id-ID",  "Bluetooth tidak diaktifkan");
        bluetooth_Map.put("ms-MY","Bluetooth tidak didayakan");
        bluetooth_Map.put("vi-VN", "Bluetooth chưa được bật");
        bluetooth_Map.put("fil-PH","Hindi pinagana ang Bluetooth");
        bluetooth_Map.put("th-TH","ไม่ได้เปิดใช้งานบลูทูธ");
        bluetooth_Map.put("zh-CN", "蓝牙未启用");

        //done
        no_printer_Map.put("en-US","No printer Connected.");
        no_printer_Map.put("id-ID",  "Tidak ada printer yang Terhubung.");
        no_printer_Map.put("ms-MY","Tiada pencetak Disambungkan.");
        no_printer_Map.put("vi-VN", "Không có máy in được kết nối.");
        no_printer_Map.put("fil-PH","Walang nakakonektang printer.");
        no_printer_Map.put("th-TH","ไม่มีเครื่องพิมพ์เชื่อมต่ออยู่");
        no_printer_Map.put("zh-CN", "没有连接的打印机");
        //confirmaiton message
        confirmationMessageMap.put("en-US","Do you want to active bluetooth");
        confirmationMessageMap.put("id-ID",  "Apakah Anda ingin mengaktifkan bluetooth");
        confirmationMessageMap.put("ms-MY","Adakah anda ingin mengaktifkan bluetooth");
        confirmationMessageMap.put("vi-VN", "Bạn có muốn kích hoạt bluetooth không");
        confirmationMessageMap.put("fil-PH","Gusto mo bang aktibong bluetooth");
        confirmationMessageMap.put("th-TH","คุณต้องการใช้งานบลูทูธหรือไม่");
        confirmationMessageMap.put("zh-CN", "您是否要启用蓝牙");
        //not now
        not_now_Map.put("en-US","Not  Now");
        not_now_Map.put("id-ID",  "Tidak sekarang");
        not_now_Map.put("ms-MY","Bukan sekarang");
        not_now_Map.put("vi-VN", "Không phải bây giờ");
        not_now_Map.put("fil-PH","Hindi ngayon");
        not_now_Map.put("th-TH","ไม่ใช่ตอนนี้");
        not_now_Map.put("zh-CN", "现在不");

        //right now
        right_now_Map.put("en-US","Right  Now");
        right_now_Map.put("id-ID",  "Sekarang");
        right_now_Map.put("ms-MY","Sekarang");
        right_now_Map.put("vi-VN", "Ngay lập tức");
        right_now_Map.put("fil-PH","Ngayon na");
        right_now_Map.put("th-TH","ตอนนี้");
        right_now_Map.put("zh-CN", "现在");

        //bluetoothis open
        bluetooth_is_openMap.put("en-US","Bluetooth is active now.");
        bluetooth_is_openMap.put("id-ID",  "Bluetooth aktif sekarang.");
        bluetooth_is_openMap.put("ms-MY","Bluetooth aktif sekarang.");
        bluetooth_is_openMap.put("vi-VN", "Bluetooth hiện đang hoạt động.");
        bluetooth_is_openMap.put("fil-PH","Aktibo na ang Bluetooth.");
        bluetooth_is_openMap.put("th-TH","บลูทูธใช้งานได้แล้ว");
        bluetooth_is_openMap.put("zh-CN", "蓝牙已激活");
        //permission denied
        permission_denied_openMap.put("en-US","Permission Denied");
        permission_denied_openMap.put("id-ID",  "Izin ditolak");
        permission_denied_openMap.put("ms-MY","Kebenaran Ditolak");
        permission_denied_openMap.put("vi-VN", "Quyền bị từ chối");
        permission_denied_openMap.put("fil-PH","Tinanggihan ang Pahintulot");
        permission_denied_openMap.put("th-TH","การอนุญาตถูกปฏิเสธ");
        permission_denied_openMap.put("zh-CN", "权限被拒绝");
        //send data

        sending_data.put("en-US","Sending Data");
        sending_data.put("id-ID",  "Mengirim Data");
        sending_data.put("ms-MY","Menghantar Data");
        sending_data.put("vi-VN", "Gửi dữ liệu");
        sending_data.put("fil-PH","Nagpapadala ng Data");
        sending_data.put("th-TH","การส่งข้อมูล");
        sending_data.put("zh-CN", "发送数据");
        //print  out
        print_out_Map.put("en-US","Print");
        print_out_Map.put("id-ID",  "Mencetak");
        print_out_Map.put("ms-MY","Cetak");
        print_out_Map.put("vi-VN", "In");
        print_out_Map.put("fil-PH","Print");
        print_out_Map.put("th-TH","พิมพ์");
        print_out_Map.put("zh-CN", "打印");

//data sending message
        data_sendingMap.put("en-US","Data Sending Complete");
        data_sendingMap.put("id-ID",  "Pengiriman Data Selesai");
        data_sendingMap.put("ms-MY","Penghantaran Data Selesai");
        data_sendingMap.put("vi-VN", "Gửi dữ liệu hoàn tất");
        data_sendingMap.put("fil-PH","Kumpleto na ang Pagpapadala ng Data");
        data_sendingMap.put("th-TH","การส่งข้อมูลเสร็จสมบูรณ์");
        data_sendingMap.put("zh-CN", "数据发送完成");
        //can not print now
        cannot_printNowgMap.put("en-US","Can not print Now. Another Print Command Running.");
        cannot_printNowgMap.put("id-ID",  "Tidak dapat mencetak Sekarang. Perintah Cetak Lainnya Berjalan.");
        cannot_printNowgMap.put("ms-MY","Tidak boleh mencetak Sekarang. Satu lagi Perintah Cetak Berjalan.");
        cannot_printNowgMap.put("vi-VN", "Không thể in bây giờ. Một lệnh in khác đang chạy.");
        cannot_printNowgMap.put("fil-PH","Hindi makapag-print Ngayon. Isa pang Print Command Running.");
        cannot_printNowgMap.put("th-TH","พิมพ์ตอนนี้ไม่ได้ กำลังรันคำสั่งพิมพ์อื่นอยู่");
        cannot_printNowgMap.put("zh-CN", "现在无法打印。另一个打印命令正在运行。");

        //color effect
        colorEffetNowgMap.put("en-US","Color Effect");
        colorEffetNowgMap.put("id-ID",  "Efek Warna");
        colorEffetNowgMap.put("ms-MY","Kesan Warna");
        colorEffetNowgMap.put("vi-VN", "Hiệu ứng màu sắc");
        colorEffetNowgMap.put("fil-PH","Epekto ng Kulay");
        colorEffetNowgMap.put("th-TH","เอฟเฟกต์สี");
        colorEffetNowgMap.put("zh-CN", "效果");

        warning_printNowgMap.put("en-US", "Warning");
        warning_printNowgMap.put("id-ID", "Peringatan");
        warning_printNowgMap.put("ms-MY", "Amaran");
        warning_printNowgMap.put("vi-VN", "Cảnh báo");
        warning_printNowgMap.put("fil-PH", "Babala");
        warning_printNowgMap.put("th-TH", "คำเตือน");
        warning_printNowgMap.put("zh-CN", "警告");

        //warning message
        cannotprint_printNowgMap.put("en-US", "Cannot print on this height and width. Change it and try again.");
        cannotprint_printNowgMap.put("id-ID", "Tidak dapat mencetak pada tinggi dan lebar ini. Ubah dan coba lagi.");
        cannotprint_printNowgMap.put("ms-MY", "Tidak dapat mencetak pada ketinggian dan lebar ini. Ubah dan cuba lagi.");
        cannotprint_printNowgMap.put("vi-VN", "Không thể in trên chiều cao và chiều rộng này. Thay đổi và thử lại.");
        cannotprint_printNowgMap.put("fil-PH", "Hindi maaring mag-print sa taas at lapad na ito. Baguhin ito at subukan muli.");
        cannotprint_printNowgMap.put("th-TH", "ไม่สามารถพิมพ์ที่ความสูงและความกว้างนี้ได้ กรุณาเปลี่ยนและลองอีกครั้ง");
        cannotprint_printNowgMap.put("zh-CN", "无法在此高度和宽度上打印。更改它然后重试。");

        //ok map

        ok_printNowgMap.put("en-US", "OK");
        ok_printNowgMap.put("id-ID", "OK");
        ok_printNowgMap.put("ms-MY", "OK");
        ok_printNowgMap.put("vi-VN", "OK");
        ok_printNowgMap.put("fil-PH", "OK");
        ok_printNowgMap.put("th-TH", "ตกลง");
        ok_printNowgMap.put("zh-CN", "确定");

        //no printer found

        noprinterFound_Map.put("en-US", "Printer details not found. Please select another printer.");
        noprinterFound_Map.put("id-ID", "Detail printer tidak ditemukan. Silakan pilih printer lain.");
        noprinterFound_Map.put("ms-MY", "Maklumat pencetak tidak dijumpai. Sila pilih pencetak lain.");
        noprinterFound_Map.put("vi-VN", "Không tìm thấy chi tiết máy in. Vui lòng chọn máy in khác.");
        noprinterFound_Map.put("fil-PH", "Hindi natagpuan ang mga detalye ng printer. Mangyaring pumili ng ibang printer.");
        noprinterFound_Map.put("th-TH", "ไม่พบรายละเอียดเครื่องพิมพ์ โปรดเลือกเครื่องพิมพ์อื่น");
        noprinterFound_Map.put("zh-CN", "未找到打印机详细信息。请选择另一台打印机。");

        //
        PrintCnvertMap.put("en-US", "Printing");
        PrintCnvertMap.put("id-ID",  "Cetakan");
        PrintCnvertMap.put("ms-MY", "Cetakan");
        PrintCnvertMap.put("vi-VN", "In ấn");
        PrintCnvertMap.put("fil-PH", "Pag-iimprenta");
        PrintCnvertMap.put("th-TH", "การพิมพ์");
        PrintCnvertMap.put("zh-CN", "打印");

        //details
        PrintCnvertDetailsMap.put("en-US", "Please wait for print.");
        PrintCnvertDetailsMap.put("id-ID",  "Silakan tunggu untuk mencetak.");
        PrintCnvertDetailsMap.put("ms-MY", "Sila tunggu untuk mencetak.");
        PrintCnvertDetailsMap.put("vi-VN", "Vui lòng đợi để in.");
        PrintCnvertDetailsMap.put("fil-PH", "Mangyaring maghintay para sa pag-iimprenta.");
        PrintCnvertDetailsMap.put("th-TH", "โปรดรอสำหรับการพิมพ์");
        PrintCnvertDetailsMap.put("zh-CN", "请等待打印。");
        dotprinteraspectrationMap.put("en-US", "Preserve Aspect Ratio");
        dotprinteraspectrationMap.put("id-ID", "Menjaga Rasio Aspek");
        dotprinteraspectrationMap.put("ms-MY", "Mengekalkan Nisbah Aspek");
        dotprinteraspectrationMap.put("vi-VN", "Bảo tồn Tỷ lệ Khung hình");
        dotprinteraspectrationMap.put("fil-PH", "I-Preserve ang Aspect Ratio");
        dotprinteraspectrationMap.put("th-TH", "สงวนอัตราส่วน");
        dotprinteraspectrationMap.put("zh-CN", "保持纵横比");
        //
        dotconnectedPrinterMap.put("en-US", "Printer Name");
        dotconnectedPrinterMap.put("id-ID", "Nama Printer");
        dotconnectedPrinterMap.put("ms-MY", "Nama Pencetak");
        dotconnectedPrinterMap.put("vi-VN", "Tên Máy In");
        dotconnectedPrinterMap.put("fil-PH", "Pangalan ng Printer");
        dotconnectedPrinterMap.put("th-TH", "ชื่อเครื่องพิมพ์");
        dotconnectedPrinterMap.put("zh-CN", "打印机名称");

//
        dotprinterdensityMap.put("en-US", "Print Density");
        dotprinterdensityMap.put("id-ID", "Kepadatan Cetak");
        dotprinterdensityMap.put("ms-MY", "Kepadatan Cetakan");
        dotprinterdensityMap.put("vi-VN", "Mật độ In");
        dotprinterdensityMap.put("fil-PH", "Damihan ng Dikit");
        dotprinterdensityMap.put("th-TH", "ความหนาของการพิมพ์");
        dotprinterdensityMap.put("zh-CN", "打印密度");

        dotprinterclearityMap.put("en-US", "Print Clarity");
        dotprinterclearityMap.put("id-ID", "Ketajaman Cetak");
        dotprinterclearityMap.put("ms-MY", "Ketajaman Cetakan");
        dotprinterclearityMap.put("vi-VN", "Rõ ràng khi In");
        dotprinterclearityMap.put("fil-PH", "Kalinawan ng Pag-print");
        dotprinterclearityMap.put("th-TH", "ความชัดของการพิมพ์");
        dotprinterclearityMap.put("zh-CN", "打印清晰度");

        dotprintercopiesMap.put("en-US", "Copies");
        dotprintercopiesMap.put("id-ID", "Salinan");
        dotprintercopiesMap.put("ms-MY", "Salinan");
        dotprintercopiesMap.put("vi-VN", "Bản sao");
        dotprintercopiesMap.put("fil-PH", "Mga Kopya");
        dotprintercopiesMap.put("th-TH", "สำเนา");
        dotprintercopiesMap.put("zh-CN", "复印件");

        dotprinterPositionRightMap.put("en-US", "Position (Right)");
        dotprinterPositionRightMap.put("id-ID", "Posisi (Kanan)");
        dotprinterPositionRightMap.put("ms-MY", "Kedudukan (Kanan)");
        dotprinterPositionRightMap.put("vi-VN", "Vị trí (Bên Phải)");
        dotprinterPositionRightMap.put("fil-PH", "Posisyon (Kanan)");
        dotprinterPositionRightMap.put("th-TH", "ตำแหน่ง (ขวา)");
        dotprinterPositionRightMap.put("zh-CN", "位置（右侧）");

        dotprinterPositionDownMap.put("en-US", "Position (Down)");
        dotprinterPositionDownMap.put("id-ID", "Posisi (Bawah)");
        dotprinterPositionDownMap.put("ms-MY", "Kedudukan (Bawah)");
        dotprinterPositionDownMap.put("vi-VN", "Vị trí (Xuống)");
        dotprinterPositionDownMap.put("fil-PH", "Posisyon (Pababa)");
        dotprinterPositionDownMap.put("th-TH", "ตำแหน่ง (ลง)");
        dotprinterPositionDownMap.put("zh-CN", "位置（下方）");

        //
        singledirectionMap.put("en-US", "Single");
        singledirectionMap.put("id-ID", "Tunggal");
        singledirectionMap.put("ms-MY", "Tunggal");
        singledirectionMap.put("vi-VN", "Đơn");
        singledirectionMap.put("fil-PH", "Iisang");
        singledirectionMap.put("th-TH", "เดี่ยว");
        singledirectionMap.put("zh-CN", "单向");
        //double
        doubleDirection.put("en-US", "Double");
        doubleDirection.put("id-ID", "Ganda");
        doubleDirection.put("ms-MY",  "Berganda");
        doubleDirection.put("vi-VN", "Đôi");
        doubleDirection.put("fil-PH",  "Dobleng");
        doubleDirection.put("th-TH",  "สองเท่า");
        doubleDirection.put("zh-CN",  "双向");
        //
        errorCopyMessage.put("en-US", "Give a valid amount.");
        errorCopyMessage.put("id-ID", "Berikan jumlah yang valid.");
        errorCopyMessage.put("ms-MY", "Berikan jumlah yang sah.");
        errorCopyMessage.put("vi-VN", "Vui lòng nhập một số tiền hợp lệ.");
        errorCopyMessage.put("fil-PH", "Magbigay ng wastong halaga.");
        errorCopyMessage.put("th-TH", "ให้จำนวนที่ถูกต้อง");
        errorCopyMessage.put("zh-CN", "请输入有效金额。");


        //
        connectedViaMap.put("en-US", "Connected Via");
        connectedViaMap.put("id-ID", "Terhubung Melalui");
        connectedViaMap.put("ms-MY", "Disambungkan Melalui");
        connectedViaMap.put("vi-VN", "Đã kết nối qua");
        connectedViaMap.put("fil-PH", "Nakakonek Sa Pamamagitan");
        connectedViaMap.put("th-TH", "เชื่อมต่อผ่าน");
        connectedViaMap.put("zh-CN", "连接方式");
        //
        failedAgainSocket.put("en-US", "Failed can not connect with printer. please click again for print.");
        failedAgainSocket.put("id-ID", "Gagal tidak dapat terhubung dengan printer. silakan klik lagi untuk mencetak.");
        failedAgainSocket.put("ms-MY", "Gagal tidak dapat bersambung dengan pencetak. sila klik sekali lagi untuk mencetak.");
        failedAgainSocket.put("vi-VN", "Không thể kết nối với máy in. Vui lòng nhấn lại để in.");
        failedAgainSocket.put("fil-PH", "Hindi ma-connect sa printer. mangyaring i-click muli para ma-print.");
        failedAgainSocket.put("th-TH", "ไม่สามารถเชื่อมต่อกับเครื่องพิมพ์ได้ โปรดคลิกอีกครั้งเพื่อพิมพ์");
        failedAgainSocket.put("zh-CN", "无法连接打印机。请再次单击打印。");

        //socket connected


        //
        socketConnected.put("en-US", "Device added to paired devices: ");
        socketConnected.put("id-ID", "Perangkat ditambahkan ke perangkat yang dipasangkan: ");
        socketConnected.put("ms-MY", "Peranti ditambah ke peranti berpasangan: ");
        socketConnected.put("vi-VN", "Thiết bị được thêm vào các thiết bị đã ghép: ");
        socketConnected.put("fil-PH", "Device na idinagdag sa mga naka-parehang mga device: ");
        socketConnected.put("th-TH", "อุปกรณ์ที่เพิ่มไปยังอุปกรณ์ที่ต่อกันแล้ว: ");
        socketConnected.put("zh-CN", "设备已添加到配对设备中：");

        //
        failedsocketConnected.put("en-US", "Failed to add device to paired devices: ");
        failedsocketConnected.put("id-ID", "Gagal menambahkan perangkat ke perangkat yang dipasangkan: ");
        failedsocketConnected.put("ms-MY", "Gagal menambah peranti ke peranti berpasangan: ");
        failedsocketConnected.put("vi-VN", "Không thể thêm thiết bị vào các thiết bị đã ghép: ");
        failedsocketConnected.put("fil-PH", "Hindi matagumpay na idagdag ang device sa mga naka-parehang mga device: ");
        failedsocketConnected.put("th-TH", "การเพิ่มอุปกรณ์ไปยังอุปกรณ์ที่ต่อกันล้มเหลว: ");
        failedsocketConnected.put("zh-CN", "添加设备到配对设备中失败：");


        pairedbutnotconnectedMap.put("en-US", "Device is paired but not connected");
        pairedbutnotconnectedMap.put("id-ID", "Perangkat sudah dipasangkan tetapi tidak terhubung");
        pairedbutnotconnectedMap.put("ms-MY", "Peranti dipadankan tetapi tidak disambungkan");
        pairedbutnotconnectedMap.put("vi-VN", "Thiết bị đã được ghép nhưng không kết nối");
        pairedbutnotconnectedMap.put("fil-PH", "Ang device ay naka-pareha ngunit hindi konektado");
        pairedbutnotconnectedMap.put("th-TH", "อุปกรณ์ถูกจับคู่แต่ไม่เชื่อมต่อ");
        pairedbutnotconnectedMap.put("zh-CN", "设备已配对但未连接");

        //
        couldnotgetMap.put("en-US", "Could not get Bluetooth");
        couldnotgetMap.put("id-ID", "Tidak dapat mengambil Bluetooth");
        couldnotgetMap.put("ms-MY", "Tidak boleh mendapat Bluetooth");
        couldnotgetMap.put("vi-VN", "Không thể lấy được Bluetooth");
        couldnotgetMap.put("fil-PH", "Hindi makuha ang Bluetooth");
        couldnotgetMap.put("th-TH", "ไม่สามารถรับ Bluetooth ได้");
        couldnotgetMap.put("zh-CN", "无法获取蓝牙");

        //
        directionMap.put("en-US", "Direction");
        directionMap.put("id-ID", "Arah");
        directionMap.put("ms-MY", "Arah");
        directionMap.put("vi-VN", "Hướng");
        directionMap.put("fil-PH", "Direksyon");
        directionMap.put("th-TH", "ทิศทาง");
        directionMap.put("zh-CN", "打印方式");

        //
        cancelMap.put("en-US", "Cancel");
        cancelMap.put("id-ID", "Batal");
        cancelMap.put("ms-MY", "Batal");
        cancelMap.put("vi-VN", "Hủy");
        cancelMap.put("fil-PH", "Kanselahin");
        cancelMap.put("th-TH", "ยกเลิก");
        cancelMap.put("zh-CN", "取消");

        selectMap.put("en-US", "Select");
        selectMap.put("id-ID", "Pilih");
        selectMap.put("ms-MY", "Pilih");
        selectMap.put("vi-VN", "Chọn");
        selectMap.put("fil-PH", "Pumili");
        selectMap.put("th-TH", "เลือก");
        selectMap.put("zh-CN", "确认");
        //
        connectMap.put("en-US", "Connect");
        connectMap.put("id-ID", "Sambung");
        connectMap.put("ms-MY", "Sambung");
        connectMap.put("vi-VN", "Kết nối");
        connectMap.put("fil-PH", "Kumonekta");
        connectMap.put("th-TH", "เชื่อมต่อ");
        connectMap.put("zh-CN", "连接");

//
        nopaperavailableMap.put("en-US", "No paper available. Please add paper on printer.");
        nopaperavailableMap.put("id-ID", "Kertas tidak tersedia. Silakan tambahkan kertas di printer.");
        nopaperavailableMap.put("ms-MY", "Kertas tidak tersedia. Sila tambah kertas pada pencetak.");
        nopaperavailableMap.put("vi-VN", "Không có giấy. Vui lòng thêm giấy vào máy in.");
        nopaperavailableMap.put("fil-PH", "Walang papel na magagamit. Mangyaring magdagdag ng papel sa printer.");
        nopaperavailableMap.put("th-TH", "ไม่มีกระดาษที่ใช้ได้ โปรดเพิ่มกระดาษในเครื่องพิมพ์");
        nopaperavailableMap.put("zh-CN", "无纸张可用。请在打印机上添加纸张。");
        //
        notprintingMap.put("en-US", "Stop Printing");
        notprintingMap.put("id-ID", "Berhenti Mencetak");
        notprintingMap.put("ms-MY", "Berhenti Mencetak");
        notprintingMap.put("vi-VN", "Dừng In");
        notprintingMap.put("fil-PH", "Tigilan ang Pag-iimprenta");
        notprintingMap.put("th-TH", "หยุดการพิมพ์");
        notprintingMap.put("zh-CN", "停止打印");
        //
        connectingMap.put("en-US", "Connecting");
        connectingMap.put("id-ID", "Menghubungkan");
        connectingMap.put("ms-MY", "Menyambungkan");
        connectingMap.put("vi-VN", "Đang kết nối");
        connectingMap.put("fil-PH", "Konektado");
        connectingMap.put("th-TH", "การเชื่อมต่อ");
        connectingMap.put("zh-CN", "连接");
        //
        waitingforsometimeMap.put("en-US", "Waiting for some time");
        waitingforsometimeMap.put("id-ID", "Menunggu beberapa saat");
        waitingforsometimeMap.put("ms-MY", "Menunggu beberapa masa");
        waitingforsometimeMap.put("vi-VN", "Đợi một chút thời gian");
        waitingforsometimeMap.put("fil-PH", "Naghihintay ng ilang sandali");
        waitingforsometimeMap.put("th-TH", "รอสักครู่");
        waitingforsometimeMap.put("zh-CN", "等待一段时间");

        //
        selectPaperMap.put("en-US", "Select Paper");
        selectPaperMap.put("id-ID", "Pilih Kertas");
        selectPaperMap.put("ms-MY", "Pilih Kertas");
        selectPaperMap.put("vi-VN", "Chọn Giấy");
        selectPaperMap.put("fil-PH", "Pumili ng Papel");
        selectPaperMap.put("th-TH", "เลือกกระดาษ");
        selectPaperMap.put("zh-CN", "选择纸张");

    }
    public String getSelectPapers(String language) {
        return selectPaperMap.getOrDefault(language,  "Select Paper");
    }
    public String getWaitingfor(String language) {
        return waitingforsometimeMap.getOrDefault(language,  "Waiting for some time");
    }
    public String getConnecting(String language) {
        return connectingMap.getOrDefault(language, "Connecting");
    }
    public String getNotPrinting(String language) {
        return notprintingMap.getOrDefault(language, "Stop Printing");
    }
    public String getNopaperAvailable(String language) {
        return nopaperavailableMap.getOrDefault(language, "No paper available. Please add paper on printer.");
    }
    public String getconneted(String language) {
        return connectMap.getOrDefault(language, "Connect");
    }
    public String getSelect(String language) {
        return selectMap.getOrDefault(language, "Select");
    }
    public String getCancel(String language) {
        return cancelMap.getOrDefault(language, "Cancel");
    }
    public String getDirection(String language) {
        return directionMap.getOrDefault(language, "Direction");
    }
    public String getCouldnotget(String language) {
        return couldnotgetMap.getOrDefault(language, "Could not get Bluetooth");
    }
    public String getPairedButNotconnected(String language) {
        return pairedbutnotconnectedMap.getOrDefault(language, "Device is paired but not connected");
    }
    public String getFailedSocketConnetced(String language) {
        return failedsocketConnected.getOrDefault(language, "Failed to add device to paired devices: ");
    }
    public String getSocketConnetced(String language) {
        return socketConnected.getOrDefault(language, "Device added to paired devices: ");
    }
    public String getSocketFailed(String language) {
        return failedAgainSocket.getOrDefault(language, "Failed can not connect with printer. please click again for print.");
    }
    public String getConnectedVia(String language) {
        return connectedViaMap.getOrDefault(language, "Connected Via");
    }public String getCopyErorMessage(String language) {
        return errorCopyMessage.getOrDefault(language, "Give a valid  amount.");
    }

    public String getdoubledirectionMap(String language) {
        return doubleDirection.getOrDefault(language, "Double");
    }
    public String getsingledirectionMap(String language) {
        return singledirectionMap.getOrDefault(language, "Single");
    }

    public String getDotPrinterDensity(String language) {
        return dotprinterdensityMap.getOrDefault(language, "Print Density");
    }
    //
    public String getDotPrinterClearity(String language) {
        return dotprinterclearityMap.getOrDefault(language, "Print Clarity");
    }
    //
    public String getCoppies(String language) {
        return dotprintercopiesMap.getOrDefault(language, "Copies");
    }
    //
    public String getdotpositionRight(String language) {
        return dotprinterPositionRightMap.getOrDefault(language, "Position (Right)");
    }
    //
    public String getdotpositionDown(String language) {
        return dotprinterPositionDownMap.getOrDefault(language, "Position (Down)");
    }
    /////////////
    public String getconnectDotpreinter(String language) {
        return dotconnectedPrinterMap.getOrDefault(language, "Printer Name");
    }
    //dot printer
    public String getDotPrinterASpectration(String language) {
        return dotprinteraspectrationMap.getOrDefault(language, "Preserve Aspect Ratio.");
    }
    //details

    public String getprintConvertDetails(String language) {
        return PrintCnvertDetailsMap.getOrDefault(language, "Please wait for print.");
    }
    public String getprintConvert(String language) {
        return PrintCnvertMap.getOrDefault(language, "Printing");
    }
    //no
    public String getNoPrinterFound(String language) {
        return noprinterFound_Map.getOrDefault(language, "Printer details not found. Please select another printer.");
    }
    //ok
    public String getOkPrint(String language) {
        return ok_printNowgMap.getOrDefault(language, "Ok");
    }
    public String getCannotPrint(String language) {
        return cannotprint_printNowgMap.getOrDefault(language, "Can not print on this height and width. Change it and try again.");
    }
    //get warning
    public String get_warninig(String language) {
        return warning_printNowgMap.getOrDefault(language, "Warning");
    }


    public String get_ColorEffetc(String language) {
        return colorEffetNowgMap.getOrDefault(language, "Color Effect");
    }

    public String get_cannotPrintNow(String language) {
        return cannot_printNowgMap.getOrDefault(language, "Can not print Now. Another Print Command Running.");
    }
    public String get_dataSendingMessage(String language) {
        return data_sendingMap.getOrDefault(language, "Data Sending Complete");
    }

    public String getPrint_out(String language) {
        return print_out_Map.getOrDefault(language, "Print Out");
    }
    public String get_sending_data(String language) {
        return sending_data.getOrDefault(language, "Sending Data");
    }
    public String get_denied(String language) {
        return permission_denied_openMap.getOrDefault(language, "Permission Denied");
    }
    public String get_bluetooth_is_open(String language) {
        return bluetooth_is_openMap.getOrDefault(language, "Bluetooth is active now.");
    }
    public String get_Right_now(String language) {
        return right_now_Map.getOrDefault(language, "Right Now");
    }
    public String get_Not_now(String language) {
        return not_now_Map.getOrDefault(language, "Not Now");
    }
    public String getConfirmation_Message(String language) {
        return confirmationMessageMap.getOrDefault(language, "Do you want to active bluetooth");
    }


    public String get_no_printer(String language) {
        return no_printer_Map.getOrDefault(language, "No printer Connected.");
    }
    public String getDone_Map(String language) {
        return done_map.getOrDefault(language, "Done");
    }
    public String get_blueMap(String language) {
        return bluetooth_Map.getOrDefault(language, "Bluetooth is not enabled");
    }
    public String get_Sync_Message(String language) {
        return sync_Map_Message.getOrDefault(language, "Bluetooth is turn on. We are sync all devices.");
    }
    public String get_Sync(String language) {
        return sync_Map.getOrDefault(language, "Sync Bluetooth Devices");
    }
    public String get_Print(String language) {
        return print_out_Map.getOrDefault(language, "Print");
    }
    public String get_constract(String language) {
        return constractMap.getOrDefault(language, "Contrast");
    }
    public String get_print_speed_max(String language) {
        return printSpeedMaxMap.getOrDefault(language, "6 Max speed.");
    }
    public String get_print_speed_min(String language) {
        return printSpeedMinMap.getOrDefault(language, "1 minimum  speed.");
    }
    public String get_printSpeed(String language) {
        return printSpeedMap.getOrDefault(language, "Print Speed");
    }
    public String get_Density(String language) {
        return printDensityMap.getOrDefault(language, "Print Density");
    }
    public String get_Print_Copy_min(String language) {
        return printCopyMinMessageMap.getOrDefault(language, "1 minimum copy ammount.");
    }
    public String get_Print_Copy(String language) {
        return printCopyMap.getOrDefault(language, "Print  Copy");
    }
    public String get_Connected(String language) {
        return connectedMap.getOrDefault(language, "Connected");
    }
    public String get_Not_Connected(String language) {
        return notConnectedMap.getOrDefault(language, "Not Connected");
    }
    public String get_Printter(String language) {
        return printerMap.getOrDefault(language, "Printer");
    }
    public String get_print_preview(String language) {
        return print_preview.getOrDefault(language, "Print Preview");
    }
    public String getPrint_setup(String language) {
        return printsetup.getOrDefault(language, "Print Setup");
    }

    public String getBluetoothDeviceText(String language) {
        return bluetoothDeviceTextMap.getOrDefault(language, "Bluetooth Device");
    }

    public String getConfirmation(String language) {
        return confirmationMap.getOrDefault(language, "Confirmation");
    }

    // Implement other getter methods similarly

    // ...
}