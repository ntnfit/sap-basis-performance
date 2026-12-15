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

## 4. Role và phân quyền

Tên role dưới đây là **đề xuất thiết kế PFCG**. Repo chưa tạo hoặc gán role tự động.

| Đối tượng | Phạm vi nên cấp | Trạng thái trong bản hiện tại |
| --- | --- | --- |
| CTO/CIO | Chỉ đọc KPI tổng hợp, không thấy tên job, chương trình, bảng hoặc đường dẫn volume | Chưa có endpoint và role tách riêng. Không dùng role Basis để cấp quyền xem trực tiếp cho lãnh đạo. |
| Basis monitoring | Catalog/intent của app, quyền gọi đúng OData service group và quyền đọc kỹ thuật theo nhiệm vụ | Các bộ đọc HANA kiểm tra `S_TCODE=ST04`. ABAP hit list kiểm tra `S_TCODE=ST03N` và lọc theo client hiện tại. Backend job hiện yêu cầu `S_BTCH_ADM` với `BTCADMIN=Y`, nên chỉ dùng cho người đã có trách nhiệm quản trị batch phù hợp. |
| Quản trị triển khai | Tạo/activate object, đăng ký service group, upload SAPUI5, quản lý ICF và instance profile | Dùng tài khoản triển khai riêng, với các quyền được cấp theo nhiệm vụ quản trị. |

1. Tạo business catalog cho app trong Launchpad và role PFCG theo đối tượng sử dụng.
2. Gán quyền gọi riêng service group. Quyền thấy tile chỉ điều khiển điều hướng, nên kiểm tra quyền API bằng cách gọi trực tiếp từng entity.
3. Chạy kiểm thử với một user Basis hợp lệ, một user thiếu quyền và một user ở client khác. Với backend hiện tại, thiếu quyền batch trả danh sách rỗng. Xác nhận không có dữ liệu khi gọi trái quyền và không xem danh sách rỗng như bằng chứng rằng hệ không có job.
4. Trước khi cấp cho CTO/CIO, tạo endpoint tổng hợp riêng, rồi xác minh tài khoản chỉ có role điều hành không đọc được các entity chi tiết. Nếu cần cho Basis chỉ đọc job, thiết kế lại kiểm tra quyền batch trước khi triển khai rộng.

## 5. Risk analysis

| Rủi ro | Mức | Kiểm soát và cách xác minh |
| --- | --- | --- |
| Lộ dữ liệu vận hành qua API chi tiết | Cao | Giới hạn service group cho nhóm Basis. Xác minh quyền trên URL OData trực tiếp, kể cả khi user không thấy tile. |
| Cấp quyền batch quá rộng | Cao | `S_BTCH_ADM` có phạm vi vượt nhu cầu xem dashboard. Giữ quyền này cho quản trị batch, dùng endpoint và kiểm tra phạm vi đọc riêng trước khi mở rộng đối tượng. |
| HTTPS mất sau restart hoặc chứng chỉ không được tin cậy | Cao | Lưu listener trong instance profile, dùng chứng chỉ được tin cậy, giới hạn truy cập qua mạng quản trị và kiểm tra lại ADT/OData sau restart. |
| Dashboard gây tải thêm cho HANA hoặc Gateway | Trung bình | Kiểm thử với lượng dữ liệu thực tế, hạn chế refresh đồng thời và theo dõi thời gian trả lời từng entity trước khi triển khai rộng. |
| KPI cũ hoặc thiếu gây quyết định sai | Trung bình | Hiển thị kỳ đo và phân biệt không có mẫu với giá trị 0. Kiểm tra collector và đối chiếu một số chỉ số với DBA Cockpit hoặc ST03N trước khi trình bày. |
| Đưa cấu hình riêng vào repo public | Cao | Chỉ đưa mã và cấu hình mẫu lên GitHub. Kiểm tra staged diff để loại credential, endpoint nội bộ, log và export từ hệ thật. |

## 6. Giữ HTTPS qua restart

Quản trị viên Basis lưu HTTPS listener vào đúng **ABAP instance profile** trong `RZ10` qua tham số `icm/server_port_<n>`. Chọn cổng đã được phê duyệt và cấu hình TLS trong `STRUST`. Listener tạo tạm trong `SMICM` không được lưu vào profile. Sau lần restart theo lịch, kiểm tra cổng trong `SMICM → Goto → Services`, rồi kiểm tra lại URL app và OData.

[Hướng dẫn SAP về deploy SAPUI5](https://help.sap.com/docs/ABAP_PLATFORM_2021/468a97775123488ab3345a0c48cadd8f/a560bd6ed4654fd1b338df065d331872.html) · [SAP Gateway service group publishing](https://help.sap.com/docs/ABAP_PLATFORM_BW4HANA/68bf513362174d54b58cddec28794093/54dcfc66cece463e9e25bc17cf5117b9.html)
