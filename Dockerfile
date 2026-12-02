FROM ghcr.io/cirruslabs/flutter:stable AS builder
WORKDIR /app

ARG API_URL=http://localhost:8081

COPY packages/gestopago_core /app/packages/gestopago_core
COPY gestopago_web /app/gestopago_web

WORKDIR /app/packages/gestopago_core
RUN flutter pub get

WORKDIR /app/gestopago_web
RUN flutter pub get
RUN flutter build web --release --no-wasm-dry-run --dart-define=API_URL=${API_URL}

FROM nginx:alpine
COPY --from=builder /app/gestopago_web/build/web /usr/share/nginx/html
COPY gestopago_web/nginx.conf.template /etc/nginx/templates/default.conf.template

ENV PORT=8080
EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]
