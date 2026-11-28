# Bài làm DevOps – ShopLite

Họ tên: Nguyễn Thế Kiên
Mã sinh viên:
Lớp:
Repository: https://github.com/NgTheKien/De001_Devops_DGNL

## Pha 1 (không dùng AI) – tự đánh dấu phần đã push trước mốc 1

- [x] 4.1.1 Git  - [x] 4.1.2 Nginx  - [x] 4.1.3 PostgreSQL
- [x] 4.2.1 Dockerfile  - [x] 4.2.2 docker-compose  - [x] 4.2.3 CI

## Pha 2 (được dùng AI)

### Báo cáo sự cố hệ thống junior/

| # | Hiện tượng (lỗi gì, xem ở đâu) | Nguyên nhân | Cách sửa | Kiểm chứng bằng lệnh nào |
|---|---|---|---|---|
| 1 | `compose up` báo `port is already allocated` cho 8080 | app và proxy cùng map cổng 8080 của máy | Bỏ `ports` của app, chỉ proxy mở 8080 | `docker compose -f junior/docker-compose.yml ps` |
| 2 | db không lên, log báo thiếu `POSTGRES_PASSWORD` (`docker compose logs db`) | compose dùng `${DB_PASS}` nhưng .env chỉ có `DB_PASSWORD` | Đổi thành `${DB_PASSWORD}` | `docker compose -f junior/docker-compose.yml logs db` |
| 3 | app chết, log `Connection to localhost:5432 refused` | `DB_HOST: localhost` là chính container app, không phải db | `DB_HOST: db` (tên dịch vụ) | `curl localhost:8080/actuator/health` thấy db UP |
| 4 | Qua proxy trả 502 Bad Gateway | nginx trỏ `app:8081`, app nghe 8080 | `proxy_pass http://app:8080` | `curl -i localhost:8080/api/products` ra 200 |
| 5 | Lần đầu trên volume trống app lỗi rồi phải restart | `depends_on` chỉ chờ container db start, chưa chờ Postgres sẵn sàng | Thêm healthcheck `pg_isready` cho db, app `depends_on: condition: service_healthy`. App có healthcheck gọi `/actuator/health`, proxy chờ app healthy | `docker compose down -v` rồi `up -d --build`, `docker compose ps` cả 2 healthy, `docker inspect -f '{{.RestartCount}}'` của app = 0 |
| 6 | (nâng cao) | | Mọi dịch vụ `restart: unless-stopped`, app `mem_limit: 512m`, chỉ proxy mở cổng | `docker inspect` xem RestartPolicy và Memory |

### Pipeline phát hành (release.yml): lỗi đã sửa

| # | Lỗi | Sửa |
|---|---|---|
| 1 | `java-version: '11'`, project cần JDK 17 (toolchain) | Đổi `'17'`, thêm `cache: gradle` |
| 2 | `./gradlew test` chạy ở gốc repo, không có gradlew ở đó | `working-directory: app` + `chmod +x gradlew` |
| 3 | `secrets.GHCR_TOKEN` không tồn tại, login lỗi | Dùng `secrets.GITHUB_TOKEN`, thêm `permissions: packages: write` |
| 4 | `context: .`, Dockerfile nằm trong `app/` | `context: ./app` |
| 5 | Tên image `ghcr.io/NgTheKien/...` có chữ hoa, ghcr từ chối | Đổi owner sang chữ thường bằng `${GITHUB_REPOSITORY_OWNER,,}` |
| 6 | (nâng cao) | Test chạy trước push nên test đỏ thì không đẩy image. Thêm tag `latest`, truyền `APP_VERSION=<tên tag>` qua build-arg |

Kiểm chứng: `git tag -a release-1 -m "Release 1" && git push origin release-1`, tab Actions xanh, đổi package sang Public, rồi `docker run -e SPRING_PROFILES_ACTIVE=local -p 8080:8080 ghcr.io/ngthekien/shoplite:release-1`, `curl localhost:8080/api/version` ra `{"version":"release-1"}`.

### Nhật ký dùng AI

| # | Bạn hỏi AI điều gì | AI gợi ý gì | Bạn giữ / sửa / bỏ, vì sao |
|---|---|---|---|
| 1 | Dán compose + nginx conf của junior, hỏi vì sao không lên | Chỉ ra trùng cổng 8080, `DB_PASS`, `DB_HOST: localhost`, nginx sai cổng 8081 | **Giữ**. Em tự kiểm lại từng lỗi bằng `docker compose logs` thấy đúng |
| 2 | Hỏi cách để app chờ db sẵn sàng | Healthcheck `pg_isready` + `condition: service_healthy`. AI có gợi ý thêm script `wait-for-it.sh` | **Giữ** healthcheck, **bỏ** wait-for-it vì phải sửa Dockerfile, compose làm được rồi |
| 3 | Build trên Mac chip M lỗi `eclipse-temurin:17-jre-alpine: no match for platform` | Bản alpine của temurin 17 không có arm64, đổi sang `17-jre-jammy` (có cả amd64 và arm64) | **Giữ**. Đổi lệnh tạo user sang `groupadd/useradd` của Ubuntu. Healthcheck dùng `curl -fs` vì image jammy có sẵn curl |
| 4 | Dán log lỗi release.yml | JDK 11, sai thư mục, secret không có, tên image chữ hoa | **Giữ**. Thêm `latest` và build-arg APP_VERSION theo phần nâng cao |
