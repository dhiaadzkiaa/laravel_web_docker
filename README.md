# laravel_web_docker
Minimal scaffold to run a Laravel app via Docker Compose and a Jenkins pipeline that builds & pushes Docker image.

## Quick run
1. Copy `.env.example` to `.env` and adjust values (DB credentials, APP_PORT, DOCKERHUB_REPO).
2. Start with:
   ```
   docker-compose up --build -d
   ```
3. App will be available at `http://localhost:<APP_PORT>` (default 8082).

## Jenkins Pipeline
A `Jenkinsfile` is included. Configure your Jenkins pipeline with credentials:
- `DOCKERHUB_USERNAME` and `DOCKERHUB_PASSWORD` (or use Jenkins Docker Hub token)
- The pipeline will build the app image from the repo and push to `DOCKERHUB_REPO`.

## Notes
- The Dockerfile runs `composer create-project` during image build — requires internet access on the host where Docker builds.
- This repo is a scaffold; when built, it will create a Laravel project and add a simple `users` route and controller for testing.

## Setelah docker-compose up
Untuk membuat tabel dan data contoh, jalankan:
```
docker-compose exec app php artisan migrate --seed --force
```
Jika terjadi error koneksi DB, tunggu beberapa detik lalu ulangi perintah di atas.
