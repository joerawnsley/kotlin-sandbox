# Stage 1: Compile Main.kt into a self-contained runnable JAR
FROM eclipse-temurin:25-jdk AS builder
WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends curl unzip ca-certificates && \
    curl -fsSL https://github.com/JetBrains/kotlin/releases/download/v2.5.0/kotlin-compiler-2.5.0.zip -o kotlin.zip && \
    unzip -q kotlin.zip -d /opt && \
    rm kotlin.zip && \
    rm -rf /var/lib/apt/lists/*

COPY src/Main.kt .
RUN /opt/kotlinc/bin/kotlinc Main.kt -include-runtime -d server.jar

# Stage 2: Minimal runtime image for ECS Fargate
FROM eclipse-temurin:25-jre
WORKDIR /app

COPY --from=builder /app/server.jar .

EXPOSE 8080
CMD ["java", "-jar", "server.jar"]