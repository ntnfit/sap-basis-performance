# SAP Basis Performance

Dashboard Fiori chỉ đọc cho SAP S/4HANA trên HANA. Màn điều hành tổng hợp đỉnh CPU, disk, batch job và tăng trưởng bảng. Các tab chi tiết dùng số liệu HANA và ABAP thu thập trên hệ đích.

## 1. Build và xem giao diện local

Cần Node.js 22+ và npm. Clone repo, vào thư mục repo rồi chạy:

```sh
npm ci
npm run ts-typecheck
npm run lint
npm run build
npm start
```

Mở [preview local](http://localhost:48136/index.html). Preview hiển thị bố cục; để kiểm tra dữ liệu thật, dùng bản triển khai cùng origin với OData.

## 2. Tạo backend trong Eclipse ADT

Dùng hệ sandbox hoặc development có SAP HANA, RAP custom entity và SAP Gateway OData V4. Phiên bản frontend được build theo SAPUI5 1.136.

1. Trong package phát triển phù hợp, tạo và activate CDS view entity `ZI_DS4_BASIS_JOB` từ [backend](backend/).
2. Tạo exception class `ZCX_DS4_BASIS_QUERY`, rồi tạo và activate các lớp `ZCL_DS4_BASIS_*QUERY`. Mỗi file `.abap` là nguồn của một class.
3. Tạo và activate sáu custom entity `ZC_DS4_BASIS_*`. Mỗi file `.asddls` là nguồn của một CDS object.
4. Tạo và activate service definition `ZUI_DS4_BASIS` từ file `.asrvd`, rồi tạo service binding `ZUI_DS4_BASIS_V4` loại **OData V4 – UI**, phiên bản `0001`.
5. Publish binding trong development client, hoặc dùng `/IWFND/V4_ADMIN` để đăng ký service group với system alias đúng của Gateway. Kiểm tra URL service do SAP trả về và cập nhật URI trong [manifest](webapp/manifest.json) nếu khác.
6. Kiểm tra `$metadata` và thử đọc mỗi entity với tài khoản Basis được cấp quyền. Backend dùng `S_TCODE` cho `ST04` và `ST03N`, cùng `S_BTCH_ADM` cho dữ liệu batch. Cấu hình quyền Gateway và quyền đọc monitoring views theo nguyên tắc cấp tối thiểu. Lịch sử phụ thuộc vào collector HANA và ST03N trên hệ đích.

## 3. Nạp SAPUI5 vào hệ SAP

1. Chạy lại `npm run build` nếu đã đổi manifest. Đầu ra nằm trong `dist/`.
2. Trong SAP GUI, vào `SE38` và chạy `/UI5/UI5_REPOSITORY_LOAD`.
3. Nhập tên app, ví dụ `ZDS4_BASIS_MON`, chọn **Upload** và chọn đúng thư mục `dist/`. Xem danh sách file rồi xác nhận upload. Chọn package và transport phù hợp với hệ đích.
4. Trong `SICF`, kiểm tra node của đúng app dưới `/sap/bc/ui5_ui5/sap/` và activate node đó nếu cần.
5. Mở `https://<sap-host>:<https-port>/sap/bc/ui5_ui5/sap/zds4_basis_mon/index-ds4.html?sap-client=<client>`. Đăng nhập và kiểm tra Executive Overview cùng ba tab chi tiết. Để thêm tile, đăng ký intent `#DS4Basis-monitor` trong catalog Launchpad và gán catalog qua role Basis phù hợp.

## 4. Giữ HTTPS qua restart

Quản trị viên Basis lưu HTTPS listener vào đúng **ABAP instance profile** trong `RZ10` qua tham số `icm/server_port_<n>`. Chọn cổng đã được phê duyệt và cấu hình TLS trong `STRUST`. Listener tạo tạm trong `SMICM` không được lưu vào profile. Sau lần restart theo lịch, kiểm tra cổng trong `SMICM → Goto → Services`, rồi kiểm tra lại URL app và OData.

[Hướng dẫn SAP về deploy SAPUI5](https://help.sap.com/docs/ABAP_PLATFORM_2021/468a97775123488ab3345a0c48cadd8f/a560bd6ed4654fd1b338df065d331872.html) · [SAP Gateway service group publishing](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/68bf513362174d54b58cddec28794093/54dcfc66cece463e9e25bc17cf5117b9.html)
