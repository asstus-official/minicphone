# ADB thấy máy ảo trước khi Android khởi động xong · ADB lists the emulator before Android finishes booting

| Mục / Field | Tiếng Việt | English |
| --- | --- | --- |
| Phân loại / Category | Thiết lập và kiểm thử máy ảo Android. | Android emulator setup and testing. |
| Hiện tượng / Symptoms | `adb devices -l` báo `device` nhưng cài hoặc mở app quá sớm có thể chưa chạy được. Công cụ của dự án báo `Wait for Android emulator … to finish booting.` nếu `sys.boot_completed` chưa là `1`. | `adb devices -l` shows `device`, but app installation or launch may be attempted too early. The project tool reports `Wait for Android emulator … to finish booting.` when `sys.boot_completed` is still different from `1`. |
| Môi trường / Environment | Máy MacBookPro11,3 chạy Windows 10 Pro x64 (19045), Intel Core i7-4850HQ, RAM 16 GiB. WHPX, Android Emulator 37.2.13.0, Platform-Tools 37.0.3. Hồ sơ Pixel 5 dùng Android 34 Google APIs x86_64, cấu hình RAM 2 GiB và phân vùng dữ liệu 10 GB. Gói kiểm thử là APK debug Android x64. Dung lượng trống lúc xảy ra hiện tượng chưa được ghi. | MacBookPro11,3 running Windows 10 Pro x64 (19045), Intel Core i7-4850HQ, 16 GiB RAM. WHPX, Android Emulator 37.2.13.0, Platform-Tools 37.0.3. The Pixel 5 profile uses Android 34 Google APIs x86_64 with 2 GiB configured RAM and a 10 GB data partition. The test package was an Android x64 debug APK. Free space at the time was unrecorded. |
| Chẩn đoán / Diagnosis | Khi tái hiện, ADB hiện `device` trong lúc `sys.boot_completed` vẫn chưa có giá trị. Kiểm tra lại thuộc tính trên đúng serial trước khi cài. | During reproduction, ADB showed `device` while `sys.boot_completed` was still empty. Check the boot property of that emulator serial before installation. |
| Xử lý / Resolution | Đợi lệnh kiểm tra trả về `1`, sau đó chạy phiên kiểm thử từ CMake. Nếu nhiều máy ảo đang chạy, truyền `APP_ANDROID_EMULATOR` với serial đúng. | Wait for the check to return `1`, then run the CMake test session. With multiple running emulators, pass the intended serial through `APP_ANDROID_EMULATOR`. |
| Kiểm chứng / Verification | Trên môi trường nêu trên, cài được APK debug và mở màn hình quay số. Mốc này xác nhận Android đã sẵn sàng chạy app. | On the environment above, the debug APK installed and the dialer opened. This confirms Android was ready to run the app. |
| Phòng tái diễn / Prevention | Đã áp dụng kiểm tra `sys.boot_completed` trước `flutter run` trong công cụ kiểm thử Android. Kịch bản ADB thủ công nên kiểm điều kiện tương tự trước lệnh cài. | The Android test tool now checks `sys.boot_completed` before `flutter run`. Manual ADB scripts should make the same check before installing. |
| Bài liên quan / Related articles | Xem [hướng dẫn môi trường](../../development-environment.md) để chọn image và ABI đúng hoặc lấy log phiên Android. | See the [environment guide](../../development-environment.md) to select a compatible image and ABI or capture Android session logs. |

```sh
adb devices -l
adb -s <serial> shell getprop sys.boot_completed
```
