# Етап 1: збірка застосунку
FROM maven:3.9.6-eclipse-temurin-17 AS builder
WORKDIR /app

# Кешуємо залежності окремим шаром
COPY pom.xml .
RUN mvn dependency:go-offline -B

COPY src ./src
RUN mvn clean package -DskipTests

# Етап 2: середовище виконання
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

# Запуск від непривілейованого користувача
RUN addgroup -S springgroup && adduser -S springuser -G springgroup

COPY --chown=springuser:springgroup --from=builder /app/target/*.jar app.jar
USER springuser:springgroup

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
