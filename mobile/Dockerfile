FROM ghcr.io/cirruslabs/flutter:stable AS build
ARG CORE_URL=http://localhost:8080
ARG PROFILES_URL=http://localhost:8081
ARG FLUTTER_VERSION=3.47.6
RUN cd "$FLUTTER_ROOT" \
    && git fetch --depth 1 origin tag ${FLUTTER_VERSION} \
    && git checkout -q ${FLUTTER_VERSION} \
    && flutter config --enable-web \
    && flutter precache --web \
    && flutter --version
WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get
COPY . .
RUN flutter build web --release \
    --dart-define=CORE_URL=${CORE_URL} \
    --dart-define=PROFILES_URL=${PROFILES_URL}

FROM nginx:alpine
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 80
