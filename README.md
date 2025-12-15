# 🎵 Offline Music Player (Flutter App)

<p align="center">
  <img src="screenshots/banner.png" width="80%" alt="App Banner">
</p>

> Ứng dụng **nghe nhạc offline** được phát triển bằng **Flutter**, hỗ trợ quét nhạc trong thiết bị, phát nền, tạo playlist, điều chỉnh tốc độ và âm lượng, cùng giao diện tối hiện đại.

---

## 🧩 Giới thiệu

**Offline Music Player** là một ứng dụng phát nhạc nội bộ trên thiết bị Android, được xây dựng bằng Flutter.
Ứng dụng cho phép:

* Quản lý và phát nhạc cục bộ.
* Tạo playlist cá nhân.
* Phát nhạc nền (background service).
* Lưu cài đặt và trạng thái người dùng.
* Giao diện hiện đại, hỗ trợ dark mode.

---

## 🚀 Màn hình ứng dụng

### 🏠 **Trang chủ – My Music**

* Hiển thị danh sách bài hát được quét từ thiết bị.
* Bộ lọc nhanh: **Recent / Artists**.
* Hiển thị album art, tên bài hát, nghệ sĩ, thời lượng.
* Có mini player luôn hiển thị bên dưới.

📸 *Ảnh minh hoạ:*

<p align="center">
  <img src="screenshots/home.png" width="300">
  <img src="screenshots/Recent.png" width="300">
  <img src="screenshots/Artists.png" width="300">
</p>

---

### 🎧 **Danh sách tất cả bài hát**

* Cho phép tìm kiếm bài hát.
* Sắp xếp linh hoạt theo tên, nghệ sĩ, album, thời lượng.
* Mini player luôn đồng bộ với bài hát đang phát.

📸 *Ảnh minh hoạ:*

<p align="center">
  <img src="screenshots/all_songs.png" width="300">
</p>

---

### 🎶 **Playlist cá nhân**

* Tạo playlist mới.
* Thêm / xoá bài hát trong playlist.
* Phát toàn bộ playlist.
* Dữ liệu được lưu lại bằng **SharedPreferences**.

📸 *Ảnh minh hoạ:*

<p align="center">
  <img src="screenshots/playlist_list.png" width="300">
</p>

---

### 📂 **Chi tiết playlist**

* Hiển thị danh sách bài hát trong playlist.
* Nút **Play All** để phát toàn bộ.
* Cho phép xoá bài hát khỏi playlist.

📸 *Ảnh minh hoạ:*

<p align="center">
  <img src="screenshots/playlist_detail.png" width="300">
</p>

---

### ▶️ **Màn hình Now Playing**

* Hiển thị ảnh bìa album, tiêu đề, nghệ sĩ.
* Thanh tiến trình thời gian.
* Nút **Play/Pause**, **Next**, **Previous**, **Shuffle**, **Repeat**.
* Điều chỉnh **âm lượng** và **tốc độ phát nhạc**.
* Có menu phụ: *Add to playlist, Share, Song info.*

📸 *Ảnh minh hoạ:*

<p align="center">
  <img src="screenshots/now_playing.png" width="300">
  <img src="screenshots/song_menu.png" width="300">
<img src="screenshots/add.png" width="300">
  <img src="screenshots/share.png" width="300">
  <img src="screenshots/info.png" width="300">

</p>

---

### ⚙️ **Màn hình Settings**

* Điều chỉnh âm lượng, tốc độ phát.
* Chuyển đổi Dark Mode.
* Dọn bộ nhớ cache.
* Hiển thị thông tin ứng dụng.

📸 *Ảnh minh hoạ:*

<p align="center">
  <img src="screenshots/settings.png" width="300">
</p>

---

## 🧠 **Tính năng nổi bật**

| Tính năng                  | Mô tả                                                                     |
| -------------------------- | ------------------------------------------------------------------------- |
| 🎵 **Phát nhạc nội bộ**    | Quét file nhạc từ thiết bị, hỗ trợ nhiều định dạng (.mp3, .m4a, .flac, …) |
| 📂 **Playlist cá nhân**    | Tạo, sửa, xoá, và lưu playlist vào bộ nhớ cục bộ                          |
| 🔁 **Shuffle / Repeat**    | Phát ngẫu nhiên hoặc lặp lại bài hát / danh sách                          |
| ⚙️ **Cài đặt người dùng**  | Lưu âm lượng, tốc độ phát, bài hát đang phát                              |
| 🔐 **Quyền truy cập động** | Xử lý cấp quyền `READ_MEDIA_AUDIO` hoặc `STORAGE` theo Android version    |
| 🧪 **Kiểm thử tự động**    | Có unit test cho `AudioPlayerService`                                     |

---

## 🧩 **Công nghệ sử dụng**

| Công nghệ              | Chức năng              |
| ---------------------- | ---------------------- |
| **Flutter**            | UI chính               |
| **Dart 3**             | Logic ứng dụng         |
| **just_audio**         | Phát nhạc              |
| **audio_service**      | Phát nhạc nền          |
| **permission_handler** | Xin quyền truy cập     |
| **on_audio_query**     | Quét file nhạc         |
| **shared_preferences** | Lưu dữ liệu người dùng |
| **provider**           | Quản lý trạng thái     |

---

## 🧪 **Kiểm thử**

Chạy lệnh kiểm thử:

```bash
flutter test
```

Kết quả:

```
00:03 +3: All tests passed!
```

---

## 🧱 **Cấu trúc thư mục**

```
lib/
 ├── models/
 ├── providers/
 ├── screens/
 ├── services/
 ├── widgets/
 ├── utils/
 └── main.dart
assets/
 ├── audio/sample_songs/
 └── images/


---

## 👨‍💻 **Tác giả**

* **Tên:** [Nguyen Chung Hieu]
* **Đề tài:** *Xây dựng ứng dụng nghe nhạc offline bằng Flutter*
* **Năm:** 2025

---

## 🖼️ Tổng hợp ảnh chụp ứng dụng

<p align="center">
  <img src="screenshots/home.png" width="200">
  <img src="screenshots/all_songs.png" width="200">
  <img src="screenshots/playlist_list.png" width="200">
  <img src="screenshots/playlist_detail.png" width="200">
  <img src="screenshots/now_playing.png" width="200">
  <img src="screenshots/settings.png" width="200">
</p>

---
