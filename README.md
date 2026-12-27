# ckad-test

Luyện thi **CKAD** (chứng chỉ Kubernetes cho lập trình viên) trên máy Windows: 20 đề, 398 câu, cụm Kubernetes thật, có đồng hồ và tự chấm điểm.

## 1. Cài đặt (một lần)

Cần Windows 10/11 64-bit, nên có 16 GB RAM và trống 20 GB ổ cứng.

1. Bấm phím Windows, gõ `powershell`, chuột phải chọn **Run as administrator**, chạy lệnh dưới rồi **khởi động lại máy**:
   ```powershell
   wsl --install --no-distribution
   ```
2. Mở lại PowerShell, cài công cụ:
   ```powershell
   winget install -e --id Git.Git
   winget install -e --id Docker.DockerDesktop
   winget install -e --id Kubernetes.kind
   winget install -e --id Kubernetes.kubectl
   ```
3. Mở **Docker Desktop**, chấp nhận điều khoản, đợi báo **Engine running**.
4. Mở cửa sổ PowerShell **mới**, tải lab về:
   ```powershell
   cd ~
   git clone https://github.com/dungnt9/ckad-test.git
   cd ckad-test
   ```

## 2. Làm câu đầu tiên

```powershell
.\lab start 6
```

Lần đầu mất vài phút. Khi hiện `Ready`, trình duyệt mở http://localhost:9090. Làm câu 1 trong terminal trên trang web:

```bash
kubectl create namespace mynamespace
kubectl run nginx --image=nginx:1.25 --restart=Never -n mynamespace
```

Chấm điểm trong PowerShell, hiện `4/4` là đúng:

```powershell
.\lab score 1
```

Chưa biết gì về Kubernetes thì đọc [Kubernetes Basics](https://kubernetes.io/docs/tutorials/kubernetes-basics/) trước.

### Tắt lab

Đóng trình duyệt **không** tắt lab, nó vẫn chạy ngầm và chiếm khoảng 1 GB RAM. Học xong thì chạy:

```powershell
.\lab stop
```

Bài đang làm được giữ nguyên. Hôm sau mở Docker Desktop rồi chạy lại `.\lab start 6` để làm tiếp.

## 3. Các lệnh

| Lệnh | Việc |
|---|---|
| `.\lab start 6` | Mở đề 6 (1 đến 20), hoặc làm tiếp nếu đang dở. Đồng hồ chạy lại từ đầu |
| `.\lab score` | Chấm cả đề, lưu vào `results/` |
| `.\lab score 3` | Chỉ chấm câu 3 |
| `.\lab stop` | Tắt, giữ bài đang làm |
| `.\lab reset` | Lưu điểm rồi xóa bài đang làm. Mở đề khác cũng tự làm việc này |
| `.\lab shell` | Mở terminal ngoài trình duyệt |
| `.\lab list` | Liệt kê các đề |
| `.\lab delete` | Gỡ lab, giữ `results/` |

Trong terminal có sẵn `k` (= `kubectl`), phím Tab, và `$do` (= `--dry-run=client -o yaml`).

## 4. Các folder

| Folder | Là gì |
|---|---|
| `results/` | Điểm và bài làm đã lưu |
| `workspace/` | File của đề đang làm. `./exam/course/3/` trong đề là `workspace/course/3/`, đừng đổi tên |
| `lab/` | Script dựng lab, không cần đụng |
| `.state/` | Thông tin kết nối cụm, đừng chia sẻ |

`workspace/` và `.state/` không bị đẩy lên GitHub.

## 5. Cách học

1. **Đề 6, 7**: cơ bản, chưa cần để ý giờ.
2. **Đề 4, 8, 10**: gần tỉ lệ đề thật nhất.
3. **Đề 1, 2, 3, 5, 11 đến 20**: bấm giờ, không xem gợi ý.
4. **Đề 9**: luyện riêng Helm, storage, debug.

Tự làm trước, bí thì tra [kubernetes.io/docs](https://kubernetes.io/docs/), sau cùng mới xem lời giải. Làm lại câu sai đến khi không cần nhìn. Điểm đậu là 66%, nên thi khi đạt trên 80% ở 3 đề mới liên tiếp.

## 6. Khi gặp lỗi

| Hiện tượng | Cách xử lý |
|---|---|
| `... is not recognized` | Mở cửa sổ PowerShell mới, vẫn lỗi thì khởi động lại máy |
| `Docker is not running` | Mở Docker Desktop, đợi **Engine running** |
| Docker báo thiếu WSL hoặc virtualization | Chạy `wsl --update`, hoặc bật **Virtualization** trong BIOS |
| `pull access denied for ckad-lab` lần đầu | Bình thường, đợi đến khi hiện `Ready` |
| `port is already allocated` | Tắt chương trình đang dùng cổng 9090 hoặc 7682 |
| Pod lỗi ngay từ đầu đề | Có thể là chủ ý, để bạn tìm và sửa |
| `curl` qua Ingress không chạy | Lab chưa có Ingress controller |
| Lab hỏng | `.\lab delete` rồi `.\lab start 6` |

Lab dùng cụm, kubeconfig và Docker riêng, nên không ảnh hưởng tới các cụm hay container khác trên máy.

## 7. Muốn sửa lab

| Muốn đổi | Sửa ở đâu | Áp dụng |
|---|---|---|
| Cổng 9090 | `lab/compose.yaml` (dòng `9090:9091`) và địa chỉ trong `lab/lab.ps1` | `.\lab stop` rồi `.\lab start 6` |
| Alias, cấu hình terminal và vim | `lab/bashrc`, `lab/vimrc` | Dựng lại |
| Phiên bản Kubernetes | `lab/kind.yaml` và dòng `kubectl` trong `lab/Dockerfile`, để cùng phiên bản | Dựng lại |
| Bản đề mới hơn | `DOJO_COMMIT` trong `lab/Dockerfile` | Dựng lại |
| Lệnh `.\lab` | `lab/lab.ps1` (trên Windows), `lab/labctl` (trong container) | `labctl` cần dựng lại |

**Dựng lại:** `.\lab reset` để lưu bài, `.\lab delete`, rồi `.\lab start 6`.

Lưu thay đổi hoặc kết quả lên GitHub:

```powershell
git add .
git commit -m "Mo ta thay doi"
git push
```

## Nguồn

Đề, lời giải và giao diện: [TiPunchLabs/ckad-dojo](https://github.com/TiPunchLabs/ckad-dojo), © 2025 Xavier Guéret, [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) (phi thương mại). Image tải đề từ đó khi build.
