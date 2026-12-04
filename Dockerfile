FROM node:24-bookworm-slim AS web
WORKDIR /build
COPY frontend/house-manager-web/package.json frontend/house-manager-web/package-lock.json ./
RUN npm ci
COPY frontend/house-manager-web/index.html frontend/house-manager-web/vite.config.js ./
COPY frontend/house-manager-web/src ./src
RUN npm run build

FROM maven:3.9.12-eclipse-temurin-25 AS backend
WORKDIR /build
COPY backend/house-manager-api/pom.xml ./
COPY backend/house-manager-api/src/main ./src/main
RUN mvn --batch-mode --no-transfer-progress -Dmaven.test.skip=true package

FROM eclipse-temurin:25-jre
WORKDIR /app
COPY --from=backend /build/target/house-manager-api-0.1.0-SNAPSHOT.jar /app/app.jar
COPY --from=web /build/dist /app/web
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
