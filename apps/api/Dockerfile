# Railway builds this from apps/api.
FROM dart:3.13 AS build
WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN dart pub get
COPY . .
RUN dart compile exe bin/server.dart -o /app/server

FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /app/server /app/server
COPY --from=build /app/content /app/content
WORKDIR /app
EXPOSE 8080
CMD ["/app/server"]
