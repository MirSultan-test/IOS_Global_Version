//
//  LanguageFile.swift
//  Runner
//
//  Created by sang on 23/3/24.
//

import Foundation
//
//  LanguageFile.swift
//  Runner
//
//  Created by sang on 3/12/23.
//

import Foundation

class LanguageFile {
        let bluetoothDevice_en = "Bluetooth Device"
        let bluetoothDevice_ind = "Perangkat Bluetooth"
        let bluetoothDevice_mal = "Peranti Bluetooth"
        let bluetoothDevice_vit = "Thiết bị Bluetooth"
        let bluetoothDevice_ph = "Bluetooth Device"
        let bluetoothDevice_thai = "อุปกรณ์บลูทูธ"
        let bluetoothDevice_chin = "蓝牙设备"
        
        func getBluetoothDeviceText(forLanguage language: String) -> String {
            switch language {
            case "en-US":
                return bluetoothDevice_en
            case "id-ID":
                return bluetoothDevice_ind
            case "ms-MY":
                return bluetoothDevice_mal
            case "vi-VN":
                return bluetoothDevice_vit
            case "fil-PH":
                return bluetoothDevice_ph
            case "th-TH":
                return bluetoothDevice_thai
            case "zh-CN":
                return bluetoothDevice_chin
            default:
                // Default to English if the language is not recognized
                return bluetoothDevice_en
            }
        }
    //confirmation
    func getConfirmation(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Confirmation"
        case "id-ID":
            return "Konfirmasi"
        case "ms-MY":
            return "Pengesahan"
        case "vi-VN":
            return "Xác nhận"
        case "fil-PH":
            return "Kumpirmasyon"
        case "th-TH":
            return "การยืนยัน"
        case "zh-CN":
            return "确认"
        default:
            // Default to English if the language is not recognized
            return "Confirmation"
        }
    }
    //confirm message
    func getConfirmation_message(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Are  you  want to pair on"
        case "id-ID":
            return "Apakah Anda ingin memasangkannya"
        case "ms-MY":
            return "Adakah anda ingin berpasangan"
        case "vi-VN":
            return "Bạn có muốn ghép đôi không"
        case "fil-PH":
            return "Gusto mo bang ipares"
        case "th-TH":
            return "คุณต้องการที่จะจับคู่บน"
        case "zh-CN":
            return "你想配对吗"
        default:
            // Default to English if the language is not recognized
            return "Are  you  want to pair on"
        }
    }
    //ok
     func getConfirmation_ok(forLanguage language: String) -> String {
            switch language {
            case "en-US":
                return "OK"
            case "id-ID":
                return "Oke"
            case "ms-MY":
                return "Okey"
            case "vi-VN":
                return "Được rồi"
            case "fil-PH":
                return "Ok"
            case "th-TH":
                return "ตกลง"
            case "zh-CN":
                return "好的"
            default:
                // Default to English if the language is not recognized
                return "Ok"
            }
        }
        //no

          func getConfirmation_No(forLanguage language: String) -> String {
                    switch language {
                    case "en-US":
                        return "No"
                    case "id-ID":
                        return "TIDAK"
                    case "ms-MY":
                        return "Tidak"
                    case "vi-VN":
                        return "KHÔNG"
                    case "fil-PH":
                        return "No"
                    case "th-TH":
                        return "เลขที่"
                    case "zh-CN":
                        return "不"
                    default:
                        // Default to English if the language is not recognized
                        return "No"
                    }
                }
    //refreshing
    func getRefreshing(forLanguage language: String) -> String {
              switch language {
              case "en-US":
                  return "Refreshing"
              case "id-ID":
                  return "Menyegarkan"
              case "ms-MY":
                  return "Menyegarkan"
              case "vi-VN":
                  return "Làm mới"
              case "fil-PH":
                  return "Nagre-refresh"
              case "th-TH":
                  return "สดชื่น"
              case "zh-CN":
                  return "清爽"
              default:
                  // Default to English if the language is not recognized
                  return "Refreshing"
              }
          }
    func getRefreshing_message(forLanguage language: String) -> String {
              switch language {
              case "en-US":
                  return "Bluetooth Devices are refreshing...."
              case "id-ID":
                  return "Perangkat Bluetooth menyegarkan...."
              case "ms-MY":
                  return "Peranti Bluetooth menyegarkan...."
              case "vi-VN":
                  return "Thiết bị Bluetooth đang được làm mới...."
              case "fil-PH":
                  return "Nagre-refresh ang mga Bluetooth Device...."
              case "th-TH":
                  return "อุปกรณ์ Bluetooth กำลังรีเฟรช...."
              case "zh-CN":
                  return "蓝牙设备令人耳目一新......"
              default:
                  // Default to English if the language is not recognized
                  return "Bluetooth Devices are refreshing...."
              }
          }
    //failed
    func getFailed(forLanguage language: String) -> String {
              switch language {
              case "en-US":
                  return "Failed"
              case "id-ID":
                  return "Gagal"
              case "ms-MY":
                  return "gagal"
              case "vi-VN":
                  return "Thất bại"
              case "fil-PH":
                  return "Nabigo"
              case "th-TH":
                  return "ล้มเหลว"
              case "zh-CN":
                  return "失败的"
              default:
                  // Default to English if the language is not recognized
                  return "Failed"
              }
          }
    func getFailed_message(forLanguage language: String) -> String {
              switch language {
              case "en-US":
                  return "Failed to connect to peripheral"
              case "id-ID":
                  return "Gagal menyambung ke periferal"
              case "ms-MY":
                  return "Gagal menyambung ke persisian"
              case "vi-VN":
                  return "Không thể kết nối với thiết bị ngoại vi"
              case "fil-PH":
                  return "Nabigong kumonekta sa peripheral"
              case "th-TH":
                  return "ไม่สามารถเชื่อมต่อกับอุปกรณ์ต่อพ่วงได้"
              case "zh-CN":
                  return "无法连接到外围设备"
              default:
                  // Default to English if the language is not recognized
                  return "Failed to connect to peripheral"
              }
          }
//connnetced
    func getConnetced(forLanguage language: String) -> String {
              switch language {
              case "en-US":
                  return "Connected"
              case "id-ID":
                  return "Terhubung"
              case "ms-MY":
                  return "Bersambung"
              case "vi-VN":
                  return "Đã kết nối"
              case "fil-PH":
                  return "Nakakonekta"
              case "th-TH":
                  return "เชื่อมต่อแล้ว"
              case "zh-CN":
                  return "连接的"
              default:
                  // Default to English if the language is not recognized
                  return "Connected"
              }
          }
    //print preview
    
    /*
     //print_preview
     func getPrint_preview(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Print Preview"
               case "id-ID":
                   return "Pratinjau Print"
               case "ms-MY":
                   return "Pratonton Cetak"
               case "vi-VN":
                   return "Xem thử bản in"
               case "fil-PH":
                   return "Print Preview"
               case "th-TH":
                   return "ตัวอย่างก่อนพิมพ์"
               default:
                   // Default to English if the language is not recognized
                   return "Print Preview"
               }
           }
     //printer
     func getPrinter(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Printer"
               case "id-ID":
                   return "Pencetak"
               case "ms-MY":
                   return "Mesin pencetak"
               case "vi-VN":
                   return "Máy in"
               case "fil-PH":
                   return "Printer"
               case "th-TH":
                   return "เครื่องพิมพ์"
               default:
                   // Default to English if the language is not recognized
                   return "Printer"
               }
           }
     //not connected
     func getNotConnected(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Not Connected"
               case "id-ID":
                   return "Tidak terhubung"
               case "ms-MY":
                   return "Tidak Bersambung"
               case "vi-VN":
                   return "Không kết nối"
               case "fil-PH":
                   return "Not Connected"
               case "th-TH":
                   return "ไม่ได้เชื่อมต่อ"
               default:
                   // Default to English if the language is not recognized
                   return "Not Connected"
               }
           }
     //print_copy
     func getPrint_Copy(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Print Copy"
               case "id-ID":
                   return "Cetak Salinan"
               case "ms-MY":
                   return "Salinan Cetak"
               case "vi-VN":
                   return "In bản sao"
               case "fil-PH":
                   return "Print Copy"
               case "th-TH":
                   return "พิมพ์สำเนา"
               default:
                   // Default to English if the language is not recognized
                   return "Print Copy"
               }
           }
     //print_copy_min
     func getPrint_Copy_min_message(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "1 minimum copy ammount."
               case "id-ID":
                   return "1 jumlah salinan minimum."
               case "ms-MY":
                   return "1 jumlah salinan minimum."
               case "vi-VN":
                   return "Số lượng bản sao tối thiểu 1."
               case "fil-PH":
                   return "1 minimum na halaga ng kopya."
               case "th-TH":
                   return "จำนวนสำเนาขั้นต่ำ 1 ชุด"
               default:
                   // Default to English if the language is not recognized
                   return "1 minimum copy ammount."
               }
           }
     //print density
     func getPrint_density(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Print Density"
               case "id-ID":
                   return "Kepadatan Cetak"
               case "ms-MY":
                   return "Ketumpatan Cetakan"
               case "vi-VN":
                   return "Mật độ in"
               case "fil-PH":
                   return "Densidad ng Print"
               case "th-TH":
                   return "ความหนาแน่นของการพิมพ์"
               default:
                   // Default to English if the language is not recognized
                   return "Print Density"
               }
           }
     //print speed
     func getPrint_speed(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Print Speed"
               case "id-ID":
                   return "Kecepatan Cetak"
               case "ms-MY":
                   return "Kelajuan Cetak"
               case "vi-VN":
                   return "Tốc độ in"
               case "fil-PH":
                   return "Bilis ng Pag-print"
               case "th-TH":
                   return "ความเร็วในการพิมพ์"
               default:
                   // Default to English if the language is not recognized
                   return "Print Speed"
               }
           }
     //speed min
     func getPrint_speed_min(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "1 minimum  speed."
               case "id-ID":
                   return "1 kecepatan minimal."
               case "ms-MY":
                   return "1 kelajuan minimum."
               case "vi-VN":
                   return "1 tốc độ tối thiểu"
               case "fil-PH":
                   return "1 pinakamababang bilis."
               case "th-TH":
                   return "1 ความเร็วขั้นต่ำ"
               default:
                   // Default to English if the language is not recognized
                   return "1 minimum  speed."
               }
           }
     //speed max
     func getPrint_speed_max(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "6 Max speed."
               case "id-ID":
                   return "6 Kecepatan maksimal."
               case "ms-MY":
                   return "6 Kelajuan maksimum."
               case "vi-VN":
                   return "6 Tốc độ tối đa."
               case "fil-PH":
                   return "6 Max na bilis."
               case "th-TH":
                   return "6 ความเร็วสูงสุด"
               default:
                   // Default to English if the language is not recognized
                   return "6 Max speed."
               }
           }
     //constract
     func getConstract(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Constract"
               case "id-ID":
                   return "Kontrak"
               case "ms-MY":
                   return "Kontrak"
               case "vi-VN":
                   return "hợp đồng"
               case "fil-PH":
                   return "Kontrata"
               case "th-TH":
                   return "สัญญา"
               default:
                   // Default to English if the language is not recognized
                   return "Constract"
               }
           }
     //print
     func getPrint(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Print"
               case "id-ID":
                   return "Mencetak"
               case "ms-MY":
                   return "Cetak"
               case "vi-VN":
                   return "In"
               case "fil-PH":
                   return "Print"
               case "th-TH":
                   return "พิมพ์"
               default:
                   // Default to English if the language is not recognized
                   return "Print"
               }
           }
     //print failed
     func getPrint_Failed(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Printing Failed"
               case "id-ID":
                   return "Pencetakan Gagal"
               case "ms-MY":
                   return "Cetakan Gagal"
               case "vi-VN":
                   return "In không thành công"
               case "fil-PH":
                   return "Nabigo ang pag-print"
               case "th-TH":
                   return "การพิมพ์ล้มเหลว"
               default:
                   // Default to English if the language is not recognized
                   return "Printing Failed"
               }
           }
     //failed message
     func getPrint_Failed_message(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Printer is not Found."
               case "id-ID":
                   return "Pencetak tidak Ditemukan."
               case "ms-MY":
                   return "Pencetak tidak Ditemui."
               case "vi-VN":
                   return "Không tìm thấy máy in."
               case "fil-PH":
                   return "Hindi Natagpuan ang Printer."
               case "th-TH":
                   return "ไม่พบเครื่องพิมพ์"
               default:
                   // Default to English if the language is not recognized
                   return "Printer is not Found."
               }
           }
     //failed Message 2
     func getPrint_Failed_message_2(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "No printer found."
               case "id-ID":
                   return "Tidak ada pencetak yang ditemukan."
               case "ms-MY":
                   return "Tiada pencetak ditemui."
               case "vi-VN":
                   return "Không tìm thấy máy in."
               case "fil-PH":
                   return "Walang nakitang printer."
               case "th-TH":
                   return "ไม่พบเครื่องพิมพ์"
               default:
                   // Default to English if the language is not recognized
                   return "No printer found."
               }
           }
     //select
     func getSelect(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Select"
               case "id-ID":
                   return "Pilih"
               case "ms-MY":
                   return "Pilih"
               case "vi-VN":
                   return "Lựa chọn"
               case "fil-PH":
                   return "Pumili"
               case "th-TH":
                   return "เลือก"
               default:
                   // Default to English if the language is not recognized
                   return "Select"
               }
           }
     //cancel
     func getCancel(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Cancel"
               case "id-ID":
                   return "Membatalkan"
               case "ms-MY":
                   return "Batal"
               case "vi-VN":
                   return "Hủy bỏ"
               case "fil-PH":
                   return "Kanselahin"
               case "th-TH":
                   return "ยกเลิก"
               default:
                   // Default to English if the language is not recognized
                   return "Cancel"
               }
           }
     //issue
     func get_Issue(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Issue"
               case "id-ID":
                   return "Masalah"
               case "ms-MY":
                   return "Isu"
               case "vi-VN":
                   return "Vấn đề"
               case "fil-PH":
                   return "Isyu"
               case "th-TH":
                   return "ปัญหา"
               default:
                   // Default to English if the language is not recognized
                   return "Issue"
               }
           }
     //issue message
     func get_Issue_message(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Can not Print Width More Than 40 in this Printer"
               case "id-ID":
                   return "Tidak Dapat Mencetak Lebar Lebih Dari 40 pada Printer ini"
               case "ms-MY":
                   return "Tidak Boleh Mencetak Lebar Lebih Daripada 40 dalam Pencetak ini"
               case "vi-VN":
                   return "Không thể in chiều rộng lớn hơn 40 trong máy in này"
               case "fil-PH":
                   return "Hindi Makapag-print ng Lapad na Higit sa 40 sa Printer na ito"
               case "th-TH":
                   return "ไม่สามารถพิมพ์ความกว้างมากกว่า 40 ในเครื่องพิมพ์นี้"
               default:
                   // Default to English if the language is not recognized
                   return "Can not Print Width More Than 40 in this Printer"
               }
           }
     //color
     func get_coloreffect(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Color Effect"
               case "id-ID":
                   return "Efek Warna"
               case "ms-MY":
                   return "Kesan Warna"
               case "vi-VN":
                   return "Hiệu ứng màu sắc"
               case "fil-PH":
                   return "Epekto ng Kulay"
               case "th-TH":
                   return "เอฟเฟกต์สี"
               default:
                   // Default to English if the language is not recognized
                   return "Color Effect"
               }
           }
     //plus
     func get_plusPrinter(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Plus"
               case "id-ID":
                   return "Plus"
               case "ms-MY":
                   return "Tambahan pula"
               case "vi-VN":
                   return "Thêm"
               case "fil-PH":
                   return "Dagdag pa"
               case "th-TH":
                   return "บวก"
               default:
                   // Default to English if the language is not recognized
                   return "Plus"
               }
           }
     func getWarningTitle(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Warning"
               case "id-ID":
                   return "Peringatan"
               case "ms-MY":
                   return "Amaran"
               case "vi-VN":
                   return "Cảnh báo"
               case "fil-PH":
                   return "Babala"
               case "th-TH":
                   return "คำเตือน"
               default:
                  
                   return "Warning"
               }
           }
     func getWarningMessage(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "You can not print on this width and height. Because it is big than our maximum width and height. So try again."
               case "id-ID":
                   return "Anda tidak dapat mencetak pada lebar dan tinggi ini. Karena itu lebih besar dari lebar dan tinggi maksimum kami. Jadi coba lagi."
               case "ms-MY":
                   return  "Anda tidak boleh mencetak pada lebar dan tinggi ini. Kerana ia lebih besar daripada lebar dan tinggi maksimum kami. Jadi cuba lagi."
               case "vi-VN":
                   return  "Bạn không thể in ở chiều rộng và chiều cao này. Bởi vì nó lớn hơn chiều rộng và chiều cao tối đa của chúng tôi. Vui lòng thử lại."
               case "fil-PH":
                   return "Hindi maaaring mag-print sa lapad at taas na ito. Dahil ito ay mas malaki kaysa sa aming maximum na lapad at taas. Kaya subukan muli."
               case "th-TH":
                   return  "คุณไม่สามารถพิมพ์ในความกว้างและความสูงนี้ได้ เพราะมันใหญ่กว่าความกว้างและความสูงสูงสุดของเรา ดังนั้นลองอีกครั้ง"
               default:
                  
                   return "You can not print on this width and height. Because it is big than our maximum width and height. So try again."
               }
           }
     //please
     func getPlease_select(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Please connect with a printer."
               case "id-ID":
                   return "Silakan hubungkan dengan printer."
               case "ms-MY":
                   return "Sila hubungkan dengan pencetak."
               case "vi-VN":
                   return     "Vui lòng kết nối với máy in."
               case "fil-PH":
                   return "Mangyaring kumonekta sa isang printer."
               case "th-TH":
                   return "กรุณาเชื่อมต่อกับเครื่องพิมพ์"
               default:
                  
                   return "Please connect with a printer."
               }
           }
     func getNodataFound(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "No data found. Please connect with another printer."
               case "id-ID":
                   return "Tidak ada data yang ditemukan. Silakan hubungkan dengan printer lain."
               case "ms-MY":
                   return "Tiada data ditemui. Sila hubungkan dengan pencetak lain."
               case "vi-VN":
                   return    "Không tìm thấy dữ liệu. Vui lòng kết nối với máy in khác."
               case "fil-PH":
                   return "Wala kang natagpuang data. Mangyaring kumonekta sa ibang printer."
               case "th-TH":
                   return "ไม่พบข้อมูล กรุณาเชื่อมต่อกับเครื่องพิมพ์อื่น."
               default:
                  
                   return "No data found. Please connect with another printer."
               }
           }
     func getReshresing(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Refresing"
               case "id-ID":
                   return "Menyegarkan"
               case "ms-MY":
                   return "Menyegarkan"
               case "vi-VN":
                   return    "Làm mới"
               case "fil-PH":
                   return "Nagre-refresh"
               case "th-TH":
                   return "สดชื่น"
               default:
                  
                   return "Refresing"
               }
           }
     func yourprinternotfound(forLanguage language: String) -> String {
               switch language {
               case "en-US":
                   return "Your printer not found. Try Again."
               case "id-ID":
                   return "Printer Anda tidak ditemukan. Coba lagi."
               case "ms-MY":
                   return "Pencetak anda tidak ditemui. Cuba lagi."
               case "vi-VN":
                   return    "Không tìm thấy máy in của bạn. Thử lại."
               case "fil-PH":
                   return "Nagre-refresh"
               case "th-TH":
                   return "ไม่พบเครื่องพิมพ์ของคุณ ลองอีกครั้ง."
               default:
                  
                   return "Your printer not found. Try Again."
               }
           }
     */
    func getPrintPreview(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Print Preview"
        case "id-ID":
            return "Pratinjau Print"
        case "ms-MY":
            return "Pratonton Cetak"
        case "vi-VN":
            return "Xem thử bản in"
        case "fil-PH":
            return "Print Preview"
        case "th-TH":
            return "ตัวอย่างก่อนพิมพ์"
        case "zh-CN":
            return "打印预览"
        default:
            return "Print Preview"
        }
    }

    func getPrinter(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Printer"
        case "id-ID":
            return "Pencetak"
        case "ms-MY":
            return "Mesin pencetak"
        case "vi-VN":
            return "Máy in"
        case "fil-PH":
            return "Printer"
        case "th-TH":
            return "เครื่องพิมพ์"
        case "zh-CN":
            return "打印机"
        default:
            return "Printer"
        }
    }

    func getNotConnected(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Not Connected"
        case "id-ID":
            return "Tidak terhubung"
        case "ms-MY":
            return "Tidak Bersambung"
        case "vi-VN":
            return "Không kết nối"
        case "fil-PH":
            return "Not Connected"
        case "th-TH":
            return "ไม่ได้เชื่อมต่อ"
        case "zh-CN":
            return "未连接"
        default:
            return "Not Connected"
        }
    }

    func getPrint_Copy(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Print Copy"
        case "id-ID":
            return "Cetak Salinan"
        case "ms-MY":
            return "Salinan Cetak"
        case "vi-VN":
            return "In bản sao"
        case "fil-PH":
            return "Print Copy"
        case "th-TH":
            return "พิมพ์สำเนา"
        case "zh-CN":
            return "打印副本"
        default:
            return "Print Copy"
        }
    }

    func getPrint_Copy_min_message(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "1 minimum copy amount."
        case "id-ID":
            return "1 jumlah salinan minimum."
        case "ms-MY":
            return "1 jumlah salinan minimum."
        case "vi-VN":
            return "Số lượng bản sao tối thiểu 1."
        case "fil-PH":
            return "1 minimum na halaga ng kopya."
        case "th-TH":
            return "จำนวนสำเนาขั้นต่ำ 1 ชุด"
        case "zh-CN":
            return "最小复印量为1。"
        default:
            return "1 minimum copy amount."
        }
    }

    // Continue this pattern for the remaining functions...
    func getPrint_density(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Print Density"
        case "id-ID":
            return "Kepadatan Cetak"
        case "ms-MY":
            return "Ketumpatan Cetakan"
        case "vi-VN":
            return "Mật độ in"
        case "fil-PH":
            return "Densidad ng Print"
        case "th-TH":
            return "ความหนาแน่นของการพิมพ์"
        case "zh-CN":
            return "打印密度"
        default:
            return "Print Density"
        }
    }

    func getPrint_speed(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Print Speed"
        case "id-ID":
            return "Kecepatan Cetak"
        case "ms-MY":
            return "Kelajuan Cetak"
        case "vi-VN":
            return "Tốc độ in"
        case "fil-PH":
            return "Bilis ng Pag-print"
        case "th-TH":
            return "ความเร็วในการพิมพ์"
        case "zh-CN":
            return "打印速度"
        default:
            return "Print Speed"
        }
    }

    func getPrint_speed_min(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "1 minimum speed."
        case "id-ID":
            return "1 kecepatan minimal."
        case "ms-MY":
            return "1 kelajuan minimum."
        case "vi-VN":
            return "1 tốc độ tối thiểu"
        case "fil-PH":
            return "1 pinakamababang bilis."
        case "th-TH":
            return "1 ความเร็วขั้นต่ำ"
        case "zh-CN":
            return "最小速度为1。"
        default:
            return "1 minimum speed."
        }
    }

    func getPrint_speed_max(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "6 Max speed."
        case "id-ID":
            return "6 Kecepatan maksimal."
        case "ms-MY":
            return "6 Kelajuan maksimum."
        case "vi-VN":
            return "6 Tốc độ tối đa."
        case "fil-PH":
            return "6 Max na bilis."
        case "th-TH":
            return "6 ความเร็วสูงสุด"
        case "zh-CN":
            return "最大速度为6。"
        default:
            return "6 Max speed."
        }
    }

    // Continue this pattern for the remaining functions...
    func getConstract(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Constract"
        case "id-ID":
            return "Kontrak"
        case "ms-MY":
            return "Kontrak"
        case "vi-VN":
            return "Hợp đồng"
        case "fil-PH":
            return "Kontrata"
        case "th-TH":
            return "สัญญา"
        case "zh-CN":
            return "合同"
        default:
            return "Constract"
        }
    }

    func getPrint(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Print"
        case "id-ID":
            return "Mencetak"
        case "ms-MY":
            return "Cetak"
        case "vi-VN":
            return "In"
        case "fil-PH":
            return "Print"
        case "th-TH":
            return "พิมพ์"
        case "zh-CN":
            return "打印"
        default:
            return "Print"
        }
    }

    func getPrint_Failed(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Printing Failed"
        case "id-ID":
            return "Pencetakan Gagal"
        case "ms-MY":
            return "Cetakan Gagal"
        case "vi-VN":
            return "In không thành công"
        case "fil-PH":
            return "Nabigo ang pag-print"
        case "th-TH":
            return "การพิมพ์ล้มเหลว"
        case "zh-CN":
            return "打印失败"
        default:
            return "Printing Failed"
        }
    }

    func getPrint_Failed_message(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Printer is not Found."
        case "id-ID":
            return "Pencetak tidak Ditemukan."
        case "ms-MY":
            return "Pencetak tidak Ditemui."
        case "vi-VN":
            return "Không tìm thấy máy in."
        case "fil-PH":
            return "Hindi Natagpuan ang Printer."
        case "th-TH":
            return "ไม่พบเครื่องพิมพ์"
        case "zh-CN":
            return "找不到打印机。"
        default:
            return "Printer is not Found."
        }
    }

    // Continue this pattern for the remaining functions...
    func getPrint_Failed_message_2(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "No printer found."
        case "id-ID":
            return "Tidak ada pencetak yang ditemukan."
        case "ms-MY":
            return "Tiada pencetak ditemui."
        case "vi-VN":
            return "Không tìm thấy máy in."
        case "fil-PH":
            return "Walang nakitang printer."
        case "th-TH":
            return "ไม่พบเครื่องพิมพ์"
        case "zh-CN":
            return "未找到打印机。"
        default:
            return "No printer found."
        }
    }

    func getSelect(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Select"
        case "id-ID":
            return "Pilih"
        case "ms-MY":
            return "Pilih"
        case "vi-VN":
            return "Lựa chọn"
        case "fil-PH":
            return "Pumili"
        case "th-TH":
            return "เลือก"
        case "zh-CN":
            return "选择"
        default:
            return "Select"
        }
    }

    func getCancel(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Cancel"
        case "id-ID":
            return "Membatalkan"
        case "ms-MY":
            return "Batal"
        case "vi-VN":
            return "Hủy bỏ"
        case "fil-PH":
            return "Kanselahin"
        case "th-TH":
            return "ยกเลิก"
        case "zh-CN":
            return "取消"
        default:
            return "Cancel"
        }
    }

    func get_Issue(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Issue"
        case "id-ID":
            return "Masalah"
        case "ms-MY":
            return "Isu"
        case "vi-VN":
            return "Vấn đề"
        case "fil-PH":
            return "Isyu"
        case "th-TH":
            return "ปัญหา"
        case "zh-CN":
            return "问题"
        default:
            return "Issue"
        }
    }

    // Continue this pattern for the remaining functions...
    func get_Issue_message(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Can not Print Width More Than 48 in this Printer"
        case "id-ID":
            return "Tidak Dapat Mencetak Lebar Lebih Dari 48 pada Printer ini"
        case "ms-MY":
            return "Tidak Boleh Mencetak Lebar Lebih Daripada 48 dalam Pencetak ini"
        case "vi-VN":
            return "Không thể in chiều rộng lớn hơn 48 trong máy in này"
        case "fil-PH":
            return "Hindi Makapag-print ng Lapad na Higit sa 48 sa Printer na ito"
        case "th-TH":
            return "ไม่สามารถพิมพ์ความกว้างมากกว่า 48 ในเครื่องพิมพ์นี้"
        case "zh-CN":
            return "此打印机无法打印超过48的宽度"
        default:
            return "Can not Print Width More Than 48 in this Printer"
        }
    }

    func get_coloreffect(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Color Effect"
        case "id-ID":
            return "Efek Warna"
        case "ms-MY":
            return "Kesan Warna"
        case "vi-VN":
            return "Hiệu ứng màu sắc"
        case "fil-PH":
            return "Epekto ng Kulay"
        case "th-TH":
            return "เอฟเฟกต์สี"
        case "zh-CN":
            return "颜色效果"
        default:
            return "Color Effect"
        }
    }

    func get_plusPrinter(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Plus"
        case "id-ID":
            return "Plus"
        case "ms-MY":
            return "Tambahan pula"
        case "vi-VN":
            return "Thêm"
        case "fil-PH":
            return "Dagdag pa"
        case "th-TH":
            return "บวก"
        case "zh-CN":
            return "加"
        default:
            return "Plus"
        }
    }

    func getWarningTitle(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Warning"
        case "id-ID":
            return "Peringatan"
        case "ms-MY":
            return "Amaran"
        case "vi-VN":
            return "Cảnh báo"
        case "fil-PH":
            return "Babala"
        case "th-TH":
            return "คำเตือน"
        case "zh-CN":
            return "警告"
        default:
            return "Warning"
        }
    }

    func getWarningMessage(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "You can not print on this width and height. Because it is big than our maximum width and height. So try again."
        case "id-ID":
            return "Anda tidak dapat mencetak pada lebar dan tinggi ini. Karena itu lebih besar dari lebar dan tinggi maksimum kami. Jadi coba lagi."
        case "ms-MY":
            return  "Anda tidak boleh mencetak pada lebar dan tinggi ini. Kerana ia lebih besar daripada lebar dan tinggi maksimum kami. Jadi cuba lagi."
        case "vi-VN":
            return  "Bạn không thể in ở chiều rộng và chiều cao này. Bởi vì nó lớn hơn chiều rộng và chiều cao tối đa của chúng tôi. Vui lòng thử lại."
        case "fil-PH":
            return "Hindi maaaring mag-print sa lapad at taas na ito. Dahil ito ay mas malaki kaysa sa aming maximum na lapad at taas. Kaya subukan muli."
        case "th-TH":
            return  "คุณไม่สามารถพิมพ์ในความกว้างและความสูงนี้ได้ เพราะมันใหญ่กว่าความกว้างและความสูงสูงสุดของเรา ดังนั้นลองอีกครั้ง"
        case "zh-CN":
            return "您不能在此宽度和高度上打印。因为它比我们的最大宽度和高度要大。所以请重试。"
        default:
            return "You can not print on this width and height. Because it is big than our maximum width and height. So try again."
        }
    }

    func getPlease_select(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Please connect with a printer."
        case "id-ID":
            return "Silakan hubungkan dengan printer."
        case "ms-MY":
            return "Sila hubungkan dengan pencetak."
        case "vi-VN":
            return     "Vui lòng kết nối với máy in."
        case "fil-PH":
            return "Mangyaring kumonekta sa isang printer."
        case "th-TH":
            return "กรุณาเชื่อมต่อกับเครื่องพิมพ์"
        case "zh-CN":
            return "请连接打印机。"
        default:
            return "Please connect with a printer."
        }
    }

    func getReshresing(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Refreshing"
        case "id-ID":
            return "Menyegarkan"
        case "ms-MY":
            return "Menyegarkan"
        case "vi-VN":
            return    "Làm mới"
        case "fil-PH":
            return "Nagre-refresh"
        case "th-TH":
            return "สดชื่น"
        case "zh-CN":
            return "刷新"
        default:
            return "Refreshing"
        }
    }

    func yourprinternotfound(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Your printer not found. Try Again."
        case "id-ID":
            return "Printer Anda tidak ditemukan. Coba lagi."
        case "ms-MY":
            return "Pencetak anda tidak ditemui. Cuba lagi."
        case "vi-VN":
            return    "Không tìm thấy máy in của bạn. Thử lại."
        case "fil-PH":
            return "Walang natagpuang printer. Subukan muli."
        case "th-TH":
            return "ไม่พบเครื่องพิมพ์ของคุณ ลองอีกครั้ง."
        case "zh-CN":
            return "未找到您的打印机。请重试。"
        default:
            return "Your printer not found. Try Again."
        }
    }
  

    func getPrint_preview(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Print Preview"
        case "id-ID":
            return "Pratinjau Print"
        case "ms-MY":
            return "Pratonton Cetak"
        case "vi-VN":
            return "Xem thử bản in"
        case "fil-PH":
            return "Print Preview"
        case "th-TH":
            return "ตัวอย่างก่อนพิมพ์"
        case "zh-CN":
            return "打印预览"
        default:
            return "Print Preview"
        }
    }

    // Continue this pattern for the remaining functions...

    // Continue this pattern for the remaining functions...

    func getNodataFound(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "No data found. Please connect with another printer."
        case "id-ID":
            return "Tidak ada data yang ditemukan. Silakan hubungkan dengan printer lain."
        case "ms-MY":
            return "Tiada data ditemui. Sila hubungkan dengan pencetak lain."
        case "vi-VN":
            return "Không tìm thấy dữ liệu. Vui lòng kết nối với máy in khác."
        case "fil-PH":
            return "Wala kang natagpuang data. Mangyaring kumonekta sa ibang printer."
        case "th-TH":
            return "ไม่พบข้อมูล กรุณาเชื่อมต่อกับเครื่องพิมพ์อื่น."
        case "zh-CN":
            return "未找到数据。请连接到另一台打印机。"
        default:
            return "No data found. Please connect with another printer."
        }
    }
    func getNoticeded(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Printing. Please wait.."
        case "id-ID":
            return "Mencetak. Mohon tunggu.."
        case "ms-MY":
            return "Mencetak. Sila tunggu.."
        case "vi-VN":
            return "Đang in. Vui lòng đợi.."
        case "fil-PH":
            return "Pag-print. Pakihintay.."
        case "th-TH":
            return "กำลังพิมพ์ โปรดรอสักครู่.."
        case "zh-CN":
            return "打印中，请稍候.."
        default:
            return "Printing. Please wait.."
        }
    }
    /*
     DispatchQueue.main.async {
         self.startPrintingNotification(message: self.languageFile.getPrinterConnect(forLanguage: self.languageCode!), title: self.languageFile.getPrintStatus(forLanguage: self.languageCode!))
     }
     */
    func getPrinterConnect(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Printer Start Connecting...."
        case "id-ID":
            return "Printer Mulai Menghubungkan...."
        case "ms-MY":
            return "Printer Bermula Menghubungkan...."
        case "vi-VN":
            return "Máy in Đang Kết Nối...."
        case "fil-PH":
            return "Printer Nagco-connect Na...."
        case "th-TH":
            return "เครื่องพิมพ์เริ่มเชื่อมต่อ...."
        case "zh-CN":
            return "打印机开始连接...."
        default:
            return "Printer Start Connecting...."
        }
    }
    func getPrintStatus(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Print Status"
        case "id-ID":
            return "Status Cetak"
        case "ms-MY":
            return "Status Cetakan"
        case "vi-VN":
            return "Trạng Thái In"
        case "fil-PH":
            return "Katayuan ng Print"
        case "th-TH":
            return "สถานะการพิมพ์"
        case "zh-CN":
            return "打印状态"
        default:
            return "Print Status"
        }
    }

    func getcurrentprinting(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Current Printing"
        case "id-ID":
            return "Cetak Saat Ini"
        case "ms-MY":
            return "Cetak Semasa"
        case "vi-VN":
            return "In ấn hiện tại"
        case "fil-PH":
            return "Kasalukuyang Pag-iimprenta"
        case "th-TH":
            return "การพิมพ์ปัจจุบัน"
        case "zh-CN":
            return "当前打印"
        default:
            return "Current Printing"
        }
    }
    func getSuccessFullyPrint(forLanguage language: String) -> String {
        switch language {
        case "en-US":
            return "Print Successfully"
        case "id-ID":
            return "Cetak Berhasil"
        case "ms-MY":
            return "Cetak Berjaya"
        case "vi-VN":
            return "In ấn thành công"
        case "fil-PH":
            return "Matagumpay na Pag-iimprenta"
        case "th-TH":
            return "พิมพ์สำเร็จ"
        case "zh-CN":
            return "打印成功"
        default:
            return "Print Successfully"
        }
    }

    func dotdevicelist(forLanguage language: String) -> String {
             switch language {
             case "en-US":
                 return "Wifi Device List"
             case "id-ID":
                 return "Daftar Perangkat Wifi"
             case "ms-MY":
                 return "Senarai Peranti Wifi"
             case "vi-VN":
                 return "Danh sách thiết bị Wifi"
             case "fil-PH":
                 return "Listahan ng Wifi Device"
             case "th-TH":
                 return "รายการอุปกรณ์ Wifi"
             case "zh-CN":
                 return "Wifi设备列表"
             default:
                 return "Wifi Device List"
             }
         }


         func connectedvia(forLanguage language: String) -> String {
             switch language {
             case "en-US":
                 return "Connected Via"
             case "id-ID":
                 return "Terhubung Melalui"
             case "ms-MY":
                 return "Disambungkan Melalui"
             case "vi-VN":
                 return "Đã kết nối qua"
             case "fil-PH":
                 return "Nakakonek Sa Pamamagitan"
             case "th-TH":
                 return "เชื่อมต่อผ่าน"
             case "zh-CN":
                 return "连接方式"
             default:
                 return "Connected Via"
             }
         }
         func connectedprintername(forLanguage language: String) -> String {
             switch language {
             case "en-US":
                 return "Printer Name"
             case "id-ID":
                 return "Nama Printer"
             case "ms-MY":
                 return "Nama Pencetak"
             case "vi-VN":
                 return "Tên Máy In"
             case "fil-PH":
                 return "Pangalan ng Printer"
             case "th-TH":
                 return "ชื่อเครื่องพิมพ์"
             case "zh-CN":
                 return "打印机名称"
             default:
                 return "Printer Name"
             }
         }
         func getCopies(forLanguage language: String) -> String {
             switch language {
             case "en-US":
                 return "Copies"
             case "id-ID":
                 return "Salinan"
             case "ms-MY":
                 return "Salinan"
             case "vi-VN":
                 return "Bản sao"
             case "fil-PH":
                 return "Kopya"
             case "th-TH":
                 return "สำเนา"
             case "zh-CN":
                 return "复印件"
             default:
                 return "Copies"
             }
         }
         func getDirection(forLanguage language: String) -> String {
             switch language {
             case "en-US":
                 return "Direction"
             case "id-ID":
                 return "Arah"
             case "ms-MY":
                 return "Arah"
             case "vi-VN":
                 return "Hướng"
             case "fil-PH":
                 return "Direksyon"
             case "th-TH":
                 return "ทิศทาง"
             case "zh-CN":
                 return "方向"
             default:
                 return "Direction"
             }
         }
         func getMarginRight(forLanguage language: String) -> String {
             switch language {
             case "en-US":
                 return "Margin (Right)"
             case "id-ID":
                 return "Margin (Kanan)"
             case "ms-MY":
                 return "Margin (Kanan)"
             case "vi-VN":
                 return "Lề (Phải)"
             case "fil-PH":
                 return "Margin (Kanan)"
             case "th-TH":
                 return "ระยะขอบ (ขวา)"
             case "zh-CN":
                 return "右边距"
             default:
                 return "Margin (Right)"
             }
         }
         func getmarginDown(forLanguage language: String) -> String {
             switch language {
             case "en-US":
                 return "Margin (Down)"
             case "id-ID":
                 return "Margin (Bawah)"
             case "ms-MY":
                 return "Margin (Bawah)"
             case "vi-VN":
                 return "Lề (Xuống)"
             case "fil-PH":
                 return "Margin (Baba)"
             case "th-TH":
                 return "ระยะขอบ (ล่าง)"
             case "zh-CN":
                 return "下边距"
             default:
                 return "Margin (Down)"
             }
         }
         func getSingleDirection(forLanguage language: String) -> String {
             switch language {
             case "en-US":
                 return "Single"
             case "id-ID":
                 return "Tunggal"
             case "ms-MY":
                 return "Tunggal"
             case "vi-VN":
                 return "Một"
             case "fil-PH":
                 return "Isang"
             case "th-TH":
                 return "ทิศทางเดียว"
             case "zh-CN":
                 return "单向"
             default:
                 return "Single"
             }
         }
         func getDoubleDirection(forLanguage language: String) -> String {
             switch language {
             case "en-US":
                 return "Double"
             case "id-ID":
                 return "Double"
             case "ms-MY":
                 return "Double"
             case "vi-VN":
                 return "Hướng"
             case "fil-PH":
                 return "Double"
             case "th-TH":
                 return "Double"
             case "zh-CN":
                 return "双向"
             default:
                 return "Double"
             }
         }
         func getSearchingPrinters(forLanguage language: String) -> String {
             switch language {
             case "en-US":
                 return "Searching Printer"
             case "id-ID":
                 return "Mencari Printer"
             case "ms-MY":
                 return "Mencari Pencetak"
             case "vi-VN":
                 return "Đang tìm kiếm máy in"
             case "fil-PH":
                 return "Naghahanap ng Printer"
             case "th-TH":
                 return "กำลังค้นหาเครื่องพิมพ์"
             case "zh-CN":
                 return "正在搜索打印机"
             default:
                 return "Searching Printer"
             }
         }
         func getSocketNotconnected(forLanguage language: String) -> String {
             let originalString = "Can not connect with ip socket. Try again"
             
             switch language {
             case "en-US":
                 return originalString
             case "id-ID":
                 return "Tidak dapat terhubung dengan soket ip. Coba lagi"
             case "ms-MY":
                 return "Tidak dapat disambungkan dengan soket IP. Cuba lagi"
             case "vi-VN":
                 return "Không thể kết nối với socket ip. Hãy thử lại"
             case "fil-PH":
                 return "Hindi ma-connect sa ip socket. Subukang muli"
             case "th-TH":
                 return "ไม่สามารถเชื่อมต่อกับซ็อกเก็ตไอพีได้ ลองอีกครั้ง"
             case "zh-CN":
                 return "无法连接到 IP 套接字。请重试"
             default:
                 return originalString
             }
         }
      //settings
      func getSettingsPage(forLanguage language: String) -> String {
          let originalString = "Settings"
          
          let languageMap: [String: String] = [
              "en-US": "Settings",
              "id-ID": "Pengaturan",
              "ms-MY": "Tetapan",
              "vi-VN": "Cài đặt",
              "fil-PH": "Mga Setting",
              "th-TH": "การตั้งค่า",
              "zh-CN": "设置"
          ]
          
          if let translatedString = languageMap[language] {
              return translatedString
          } else {
              return originalString
          }
      }
      func getconnectedBluetooth(forLanguage language: String) -> String {
          let originalString = "Connected Bluetooth"
          
          switch language {
          case "en-US":
              return originalString
          case "id-ID":
              return "Bluetooth Terhubung"
          case "ms-MY":
              return "Bluetooth Disambungkan"
          case "vi-VN":
              return "Bluetooth Đã Kết Nối"
          case "fil-PH":
              return "Nakakonektang Bluetooth"
          case "th-TH":
              return "เชื่อมต่อบลูทูธ"
          case "zh-CN":
              return "蓝牙已连接"
          default:
              return originalString
          }
      }
      func getssetprinterwifi(forLanguage language: String) -> String {
          let originalString = "Set printer WiFi"
          
          switch language {
          case "en-US":
              return originalString
          case "id-ID":
              return "Atur WiFi printer"
          case "ms-MY":
              return "Tetapkan WiFi pencetak"
          case "vi-VN":
              return "Cài đặt WiFi máy in"
          case "fil-PH":
              return "I-set ang WiFi ng printer"
          case "th-TH":
              return "ตั้งค่า WiFi เครื่องพิมพ์"
          case "zh-CN":
              return "设置打印机 WiFi"
          default:
              return originalString
          }
      }

      func getWifiName(forLanguage language: String) -> String {
          let originalString = "Wifi Name"
          
          switch language {
          case "en-US":
              return originalString
          case "id-ID":
              return "Nama Wifi"
          case "ms-MY":
              return "Nama Wifi"
          case "vi-VN":
              return "Tên Wifi"
          case "fil-PH":
              return "Pangalan ng Wifi"
          case "th-TH":
              return "ชื่อ Wifi"
          case "zh-CN":
              return "Wifi 名称"
          default:
              return originalString
          }
      }
      func pleaseselectaprinter(forLanguage language: String) -> String {
          let originalString = "Select a WiFi"
             
             let languageMap: [String: String] = [
                 "en-US": "Select a Wifi",
                 "id-ID": "Pilih Wifi",
                 "ms-MY": "Pilih Wifi",
                 "vi-VN": "Chọn Wifi",
                 "fil-PH": "Pumili ng Wifi",
                 "th-TH": "เลือก Wifi",
                 "zh-CN": "选择 Wifi"
             ]
             
             if let translatedString = languageMap[language] {
                 return translatedString
             } else {
                 return originalString
             }
      }
      func getsetttttttt(forLanguage language: String) -> String {
          let originalSetString = "Set"
          let setTranslations: [String: String] = [
                 "en-US": "Set",
                 "id-ID": "Set",
                 "ms-MY": "Set",
                 "vi-VN": "Thiết lập",
                 "fil-PH": "Itakda",
                 "th-TH": "ตั้งค่า",
                 "zh-CN": "设置"
             ]
             
             if let translatedString = setTranslations[language] {
                 return translatedString
             } else {
                 return originalSetString
             }
      }
      func getPasswordPage(forLanguage language: String) -> String {
          let originalString = "Password"
          
          switch language {
          case "en-US":
              return originalString
          case "id-ID":
              return "Kata Sandi"
          case "ms-MY":
              return "Kata Laluan"
          case "vi-VN":
              return "Mật Khẩu"
          case "fil-PH":
              return "Password"
          case "th-TH":
              return "รหัสผ่าน"
          case "zh-CN":
              return "密码"
          default:
              return originalString
          }
      }
      func settngsconfirmation(forLanguage language: String) -> String {
          let originalString = "Are you want to settings printer on this wifi 😊?"
          
          let languageMap: [String: String] = [
              "en-US": "Are you want to settings printer on this wifi 😊?",
              "id-ID": "Apakah Anda ingin mengatur printer pada wifi ini 😊?",
              "ms-MY": "Adakah anda mahu menetapkan pencetak pada wifi ini 😊?",
              "vi-VN": "Bạn có muốn cài đặt máy in trên wifi này không 😊?",
              "fil-PH": "Gusto mo bang i-setup ang printer sa wifi na ito 😊?",
              "th-TH": "คุณต้องการตั้งค่าเครื่องพิมพ์บน wifi นี้หรือไม่ 😊?",
              "zh-CN": "您要在此 WiFi 上设置打印机吗 😊?"
          ]
          
          if let translatedString = languageMap[language] {
              return translatedString
          } else {
              return originalString
          }
      }
      func getWaringnnnnnnn(forLanguage language: String, phrase: String) -> String {
          let translations: [String: [String: String]] = [
              "en-US": [

                  "Please enter password. Password is empty.": "Please enter password. Password is empty."
              ],
              "id-ID": [
                  
                  "Please enter password. Password is empty.": "Harap masukkan kata sandi. Kata sandi kosong."
              ],
              "ms-MY": [
                 
                  "Please enter password. Password is empty.": "Sila masukkan kata laluan. Kata laluan kosong."
              ],
              "vi-VN": [
                  
                  "Please enter password. Password is empty.": "Vui lòng nhập mật khẩu. Mật khẩu trống."
              ],
              "fil-PH": [
                
                  "Please enter password. Password is empty.": "Pakilagay ang password. Walang laman ang password."
              ],
              "th-TH": [
                  
                  "Please enter password. Password is empty.": "กรุณาใส่รหัสผ่าน รหัสผ่านว่างเปล่า"
              ],
              "zh-CN": [
                
                  "Please enter password. Password is empty.": "请输入密码。密码为空。"
              ]
          ]
          
          if let languagePhrases = translations[language], let translatedString = languagePhrases[phrase] {
              return translatedString
          } else {
              return phrase
          }
      }
    func getWifiNamedddd(forLanguage language: String) -> String {
        let originalString = "Wifi Name"
        
        let languageMap: [String: String] = [
            "en-US": "Wifi Name",
            "id-ID": "Nama Wifi",
            "ms-MY": "Nama Wifi",
            "vi-VN": "Tên Wifi",
            "fil-PH": "Pangalan ng Wifi",
            "th-TH": "ชื่อ Wifi",
            "zh-CN": "Wifi 名称",
        ]
        
        if let translatedString = languageMap[language] {
            return translatedString
        } else {
            return originalString
        }
    }
    func getconnectingdot(forLanguage language: String) -> String {
        let originalString = "Connecting"
        
        switch language {
        case "en-US":
            return originalString
        case "id-ID":
            return "Menghubungkan"
        case "ms-MY":
            return "Menghubungkan"
        case "vi-VN":
            return "Đang kết nối"
        case "fil-PH":
            return "Nagkakabit"
        case "th-TH":
            return "เชื่อมต่อ"
        case "zh-CN":
            return "连接中"
        default:
            return originalString
        }
    }
    func confirmation_set(forLanguage language: String) -> String {
        let originalString = "OK"
        
        switch language {
        case "en-US":
            return originalString
        case "id-ID":
            return "OK"
        case "ms-MY":
            return "OK"
        case "vi-VN":
            return "Đồng Ý"
        case "fil-PH":
            return "OK"
        case "th-TH":
            return "ตกลง"
        case "zh-CN":
            return "确定"
        default:
            return originalString
        }
    }

    func inputInterface(forLanguage language: String) -> String {
        let originalString = "IP Address"
        
        switch language {
        case "en-US":
            return originalString
        case "id-ID":
            return "Alamat IP"
        case "ms-MY":
            return "Alamat IP"
        case "vi-VN":
            return "Địa Chỉ IP"
        case "fil-PH":
            return "IP Address"
        case "th-TH":
            return "ที่อยู่ IP"
        case "zh-CN":
            return "IP地址"
        default:
            return originalString
        }
    }

    func getInputPrinter(forLanguage language: String) -> String {
        let originalString = "Input Printer"
        
        switch language {
        case "en-US":
            return originalString
        case "id-ID":
            return "Masukkan Printer"
        case "ms-MY":
            return "Masukkan Pencetak"
        case "vi-VN":
            return "Nhập Máy In"
        case "fil-PH":
            return "Ilagay ang Printer"
        case "th-TH":
            return "ป้อนเครื่องพิมพ์"
        case "zh-CN":
            return "输入打印机"
        default:
            return originalString
        }
    }

    func getIPAddress(forLanguage language: String) -> String {
        let originalString = "Enter IP address"
        
        switch language {
        case "en-US":
            return originalString
        case "id-ID":
            return "Masukkan Alamat IP"
        case "ms-MY":
            return "Masukkan Alamat IP"
        case "vi-VN":
            return "Nhập Địa Chỉ IP"
        case "fil-PH":
            return "Ilagay ang IP Address"
        case "th-TH":
            return "ป้อนที่อยู่ IP"
        case "zh-CN":
            return "输入IP地址"
        default:
            return originalString
        }
    }

    func searchinggggg(forLanguage language: String) -> String {
        let originalString = "Searching"
        
        switch language {
        case "en-US":
            return originalString
        case "id-ID":
            return "Mencari"
        case "ms-MY":
            return "Mencari"
        case "vi-VN":
            return "Đang Tìm Kiếm"
        case "fil-PH":
            return "Hinahanap"
        case "th-TH":
            return "กำลังค้นหา"
        case "zh-CN":
            return "搜索中"
        default:
            return originalString
        }
    }
    func WarningtoTurnOn(forLanguage language: String) -> String {
        let originalString = "Printer is not found. Please turn on internet, then try again."
        
        switch language {
        case "en-US":
            return originalString
        case "id-ID":
            return "Printer tidak ditemukan. Hidupkan internet, lalu coba lagi."
        case "ms-MY":
            return "Pencetak tidak dijumpai. Hidupkan internet, kemudian cuba semula."
        case "vi-VN":
            return "Không tìm thấy máy in. Vui lòng bật internet, sau đó thử lại."
        case "fil-PH":
            return "Hindi matagpuan ang printer. Paki-on ang internet, pagkatapos ay subukan muli."
        case "th-TH":
            return "ไม่พบเครื่องพิมพ์ กรุณาเปิดอินเทอร์เน็ตแล้วลองอีกครั้ง"
        case "zh-CN":
            return "未找到打印机。请打开互联网，然后重试。"
        default:
            return originalString
        }
    }

}
