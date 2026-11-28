# Giai doan build: Gradle + JDK 17
FROM gradle:8.10-jdk17 AS build
WORKDIR /src
COPY . .
RUN gradle bootJar --no-daemon

# Giai doan chay: chi JRE 17 + jar (ban jammy co ca amd64 va arm64)
FROM eclipse-temurin:17-jre-jammy
WORKDIR /app

ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}

RUN groupadd -r shop && useradd -r -g shop shop
COPY --from=build --chown=shop:shop /src/build/libs/shoplite.jar app.jar
USER shop

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
