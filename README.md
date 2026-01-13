# 🍽️ HỆ THỐNG QUẢN LÝ NHÀ HÀNG (Web API & Flutter App)

> **BÀI THI KẾT THÚC HỌC PHẦN: LẬP TRÌNH WEB API & ỨNG DỤNG MOBILE**
>
> 👨‍🎓 **Sinh viên thực hiện:** [ĐIỀN TÊN CỦA BẠN VÀO ĐÂY]
> 🆔 **Mã sinh viên:** 1771020643
> 🏫 **Lớp:** [ĐIỀN LỚP CỦA BẠN VÀO ĐÂY]

---

## 📖 1. Giới Thiệu Dự Án

Dự án là một hệ thống toàn diện mô phỏng quy trình hoạt động của nhà hàng, bao gồm:
1.  **Backend (Node.js):** Cung cấp API RESTful quản lý dữ liệu, xác thực JWT, xử lý database SQLite.
2.  **Frontend (Flutter App):** Ứng dụng di động đa nền tảng (Android/iOS) cho khách hàng và quản trị viên.

---

## 🛠️ 2. Công Nghệ Sử Dụng

| Phần | Công nghệ / Thư viện |
| :--- | :--- |
| **Backend** | Node.js, Express.js, SQLite, Sequelize (ORM), JWT, Bcrypt |
| **Frontend** | Flutter (Dart), Provider, HTTP Client |
| **Tools** | VS Code, Postman, DB Browser for SQLite, Git |

---

## 🚀 3. Tính Năng Chi Tiết

### 👤 User (Khách Hàng) - Theme Màu Cam
* **Đăng ký / Đăng nhập:** Tạo tài khoản và bảo mật với Token.
* **Xem Thực Đơn:**
    * Danh sách món ăn cập nhật từ Server.
    * **Tìm kiếm món ăn:** Theo tên món (Search Bar).
    * Xem chi tiết: Ảnh, giá, mô tả, đánh giá sao, trạng thái (Cay/Chay).
* **Đặt Bàn (Booking):** Chọn ngày, giờ, số lượng khách.
* **Quản Lý Đơn Hàng:**
    * Xem lịch sử đặt bàn.
    * **Gọi Món (Nâng cao):** Cho phép chọn nhiều món, tăng giảm số lượng ngay trong đơn đặt bàn.
    * Xem tổng tiền tạm tính.
    * Hủy đơn (khi trạng thái chưa hoàn thành).

### 🛡️ Admin (Quản Trị Viên) - Theme Màu Đỏ
* **Quản Lý Thực Đơn:**
    * Thêm món ăn mới (Nhập tên, giá, ảnh, danh mục...).
    * Xóa món ăn (Có kiểm tra ràng buộc dữ liệu).
* **Giao Diện Riêng:** Ẩn các nút đặt hàng, thay bằng các công cụ quản lý.

---

## ⚙️ 4. Hướng Dẫn Cài Đặt & Khởi Chạy

### 🟢 Bước 1: Khởi chạy Backend (Server)

Yêu cầu: Máy tính đã cài **Node.js**.

1.  Mở Terminal, di chuyển vào thư mục Backend:
    ```bash
    cd web_api_1771020643
    ```
2.  Cài đặt thư viện:
    ```bash
    npm install
    ```
3.  **Khởi tạo Database & Dữ liệu mẫu (Quan trọng):**
    ```bash
    npx sequelize-cli db:migrate
    npx sequelize-cli db:seed:all
    ```
4.  Chạy Server:
    ```bash
    node src/app.js
    ```
    > Server sẽ chạy tại: `http://localhost:3000`

### 🔵 Bước 2: Khởi chạy Frontend (Flutter App)

Yêu cầu: Máy tính đã cài **Flutter SDK**.

1.  Mở Terminal mới, di chuyển vào thư mục App:
    ```bash
    cd flutter_app_1771020643
    ```
2.  Cài đặt thư viện Dart:
    ```bash
    flutter pub get
    ```
3.  Chạy ứng dụng:
    ```bash
    flutter run
    ```

> **⚠️ LƯU Ý KHI CHẠY TRÊN MÁY ẢO ANDROID:**
> Nếu dùng Android Emulator, bạn cần đổi địa chỉ IP trong file `lib/services/api_service.dart`:
> * Đổi `http://localhost:3000` thành `http://10.0.2.2:3000`.

---

## 🔐 5. Tài Khoản Demo (Seeder)

Dữ liệu mẫu đã có sẵn 2 tài khoản để test phân quyền:

| Vai Trò | Email (Tài khoản) | Mật Khẩu | Quyền Hạn |
| :--- | :--- | :--- | :--- |
| **ADMIN** | `admin@test.com` | `123456` | Thêm/Xóa món, Quản trị hệ thống |
| **USER** | `sv1771020643@test.com` | `123456` | Đặt bàn, Gọi món, Xem lịch sử |

---

## 📂 6. Cấu Trúc Thư Mục Dự Án

```text
WEB_API_MOBILE_PROJECT/
│
├── web_api_1771020643/           # Code Backend (Node.js)
│   ├── src/
│   │   ├── config/               # Cấu hình DB
│   │   ├── controllers/          # Logic xử lý API
│   │   ├── models/               # Định nghĩa Model Sequelize
│   │   ├── routes/               # Định tuyến (URL)
│   │   └── app.js                # File chính
│   └── database.sqlite           # File dữ liệu
│
├── flutter_app_1771020643/       # Code Frontend (Flutter)
│   ├── lib/
│   │   ├── models/               # Class dữ liệu (MenuItem...)
│   │   ├── screens/              # Giao diện (UI)
│   │   │   ├── login_screen.dart # Đăng nhập
│   │   │   ├── menu_screen.dart  # Trang chủ & Tìm kiếm
│   │   │   ├── history_screen.dart # Lịch sử & Gọi món
│   │   │   ├── booking_screen.dart # Đặt bàn
│   │   │   └── ...
│   │   ├── services/             # Gọi API (api_service.dart)
│   │   └── main.dart             # File chính
│   └── pubspec.yaml              # Quản lý thư viện
│
└── README.md                     # Tài liệu hướng dẫn
