FROM maven:3.8.1-openjdk-17 AS build

WORKDIR /ecommerce-platform-auth-service

COPY pom.xml .

RUN mvn dependency:go-offline

COPY src /ecommerce-platform-auth-service/src

RUN mvn package -DskipTests

FROM eclipse-temurin:17-jre

WORKDIR /ecommerce-platform-auth-service

COPY --from=build /ecommerce-platform-auth-service/target/*.jar ecommerce-platform-auth-service.jar

EXPOSE 8081

RUN apt-get update && apt-get install -y curl

CMD ["java", "-jar", "ecommerce-platform-auth-service.jar"]
