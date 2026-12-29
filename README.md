# iDevice Diagnostics

Ứng dụng iOS viết bằng **SwiftUI**, dùng để kiểm tra toàn bộ phần cứng của iPhone:
màn hình, cảm ứng, loa, micro, rung, camera, cảm biến, kết nối và hệ thống.

Giao diện dùng hoàn toàn thành phần mặc định của Apple (`NavigationStack`, `List`,
`Form`, SF Symbols) — không có hệ thống thiết kế riêng.

## Hai ngôn ngữ, chữ ngắn

Toàn bộ chữ trong app có hai bản, đổi ngay trong app bằng nút hình quả địa cầu ở góc
trên bên trái:

- **English** — viết theo **ASD-STE100** (Simplified Technical English): câu mệnh lệnh,
  chủ động, mỗi câu một ý, câu hướng dẫn dưới 20 từ.
- **Tiếng Việt** — bản rút gọn tương đương.

Cách làm: một hàm `T(en, vi)` trong `Core/Localization.swift` đọc `LanguageStore.shared`.
Lựa chọn lưu vào `UserDefaults`; `NavigationStack` gắn `.id(lang.language)` nên cả cây
màn hình vẽ lại ngay khi đổi.

> Chuỗi nào tính một lần (ví dụ `static`) thì phải khai báo là computed property,
> nếu không nó giữ nguyên ngôn ngữ lúc khởi tạo.

## Chạy tất cả bài test

Nút **Run all tests / Chạy tất cả bài test** ở màn hình chính mở một phiên chạy tuần tự
đủ 44 bài (`Core/RunAllSession.swift`):

- Thanh tiến độ và số thứ tự `n / 44` trên đầu màn hình.
- Chấm **Đạt** hoặc **Lỗi** là tự sang bài kế tiếp; **Bỏ qua** để nhảy qua.
- **Dừng** để thoát giữa chừng.
- Hết bài thì hiện bảng tổng kết, liệt kê bài lỗi và cho chia sẻ báo cáo.

## Chạy thử

```bash
open iDeviceDiagnostics.xcodeproj
```

Chọn scheme `iDeviceDiagnostics`, chọn máy thật rồi bấm Run (⌘R).

Hoặc build bằng dòng lệnh:

```bash
xcodebuild -project iDeviceDiagnostics.xcodeproj -scheme iDeviceDiagnostics -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' build
```

> Hầu hết bài kiểm tra cần **máy thật**. Trên Simulator, những bài đó tự hiện cảnh báo
> màu cam vì phần cứng tương ứng không tồn tại.

- Yêu cầu: Xcode 16 trở lên, iOS 17.0 trở lên, chỉ chạy trên iPhone.
- Bundle ID: `com.perseverance.iDeviceDiagnostics` (đổi trong Signing & Capabilities nếu cần).

## 44 hạng mục kiểm tra

| Nhóm | Hạng mục |
|---|---|
| Màn hình & Cảm ứng (6) | Điểm chết & màu sắc · Cảm ứng toàn màn hình · Đa điểm chạm · Lực nhấn & vùng chạm · Độ sáng · Thông số màn hình |
| Âm thanh (6) | Loa ngoài (trái/phải/stereo) · Loa thoại · Micro (ghi âm + VU meter) · Tai nghe & đường ra âm thanh · Nút âm lượng · Gạt chuông/im lặng |
| Rung & Haptic (2) | Rung hệ thống · Taptic Engine (impact, notification, selection, Core Haptics) |
| Camera & Đèn flash (4) | Camera sau · Camera trước · Danh sách ống kính · Đèn flash |
| Cảm biến (10) | Gia tốc kế · Con quay hồi chuyển · Từ kế · La bàn · Cảm biến tư thế · Áp kế & độ cao · Tiệm cận · Bộ đếm bước · Xoay màn hình · Nhận diện lắc |
| Kết nối (6) | Wi-Fi & dữ liệu di động · Nhà mạng & sóng · Bluetooth · GPS/Định vị · NFC · Tốc độ mạng |
| Hệ thống (10) | Pin & sạc · Nhiệt độ · Bộ nhớ trong · RAM · CPU & benchmark · Thông tin thiết bị · Face ID/Touch ID · Thông báo · Bảng tạm · Bàn phím |

Mỗi bài có thanh chấm **Đạt / Lỗi** cố định dưới đáy. Kết quả lưu vào `UserDefaults`
và tổng hợp ở màn hình **Báo cáo**, có nút chia sẻ báo cáo dạng văn bản (song ngữ theo
ngôn ngữ đang chọn).

## Cấu trúc thư mục

```
iDeviceDiagnostics/
├── App/          điểm vào ứng dụng
├── Core/         danh mục bài test, lưu kết quả, khung màn hình dùng chung,
│                 Localization (hàm T) và RunAllSession (chạy tuần tự)
├── Support/      ToneGenerator, MicRecorder, MotionCenter, LocationCenter,
│                 CameraModel, TouchTracker
├── Views/        một thư mục cho mỗi nhóm bài kiểm tra
└── Assets.xcassets
Tools/GenerateAppIcon.swift   sinh lại app icon 1024×1024
```

Project dùng **PBXFileSystemSynchronizedRootGroup** (Xcode 16+), nên thêm file `.swift`
mới vào thư mục `iDeviceDiagnostics/` là Xcode tự nhận, không cần sửa `project.pbxproj`.

## Quyền truy cập

Các chuỗi mô tả quyền được khai báo qua build setting `INFOPLIST_KEY_*`:
micro, camera, vị trí, chuyển động, Face ID, Bluetooth, thư viện ảnh, NFC.

### Bật NFC

Bài kiểm tra NFC cần capability chưa được bật sẵn (để project build được với mọi tài khoản):

1. Mở target `iDeviceDiagnostics` → tab **Signing & Capabilities**
2. Bấm **+ Capability** → thêm **Near Field Communication Tag Reading**

Chưa bật thì màn hình NFC vẫn mở được nhưng nút quét bị khoá.

## Sinh lại app icon

Icon là hình iPhone với đường nhịp tim ECG và sóng âm — ý tưởng "khám sức khoẻ thiết bị".

```bash
swift Tools/GenerateAppIcon.swift "$PWD/iDeviceDiagnostics/Assets.xcassets/AppIcon.appiconset/AppIcon1024.png"
```

## Ảnh màn hình

`Screenshots/` chứa 18 ảnh PNG chụp trên iPhone 17 Pro Max, **1320 × 2868 px** — đúng
kích thước App Store Connect yêu cầu cho màn 6.9 inch, dùng upload được ngay.

| Tiền tố | Nội dung |
|---|---|
| `en-01` … `en-09` | Bản tiếng Anh (ASD-STE100) |
| `vi-01` … `vi-09` | Bản tiếng Việt |

Mỗi bộ gồm: màn hình chính, ba đoạn cuộn của danh sách bài test, Thông tin máy, CPU kèm
kết quả benchmark, Đa điểm chạm, phiên Chạy tất cả, và màn Báo cáo.

Chụp lại bằng:

```bash
xcrun simctl io booted screenshot --type=png Screenshots/ten-anh.png
```

## Giới hạn đã biết

- **Tên nhà mạng**: từ iOS 16 Apple đã khoá API, app chỉ đọc được công nghệ sóng (LTE, 5G NR…).
- **Tình trạng pin** (dung lượng tối đa, số chu kỳ sạc): iOS không mở API, phải xem trong Cài đặt.
- **Nhiệt độ**: chỉ có 4 mức do hệ thống báo, không có số đo độ C.
- **Cảm biến ánh sáng môi trường**: không có API công khai.
- **Tốc độ mạng**: bài test tải dữ liệu từ `speed.cloudflare.com`, có thể đổi máy chủ ngay trong màn hình đó.
