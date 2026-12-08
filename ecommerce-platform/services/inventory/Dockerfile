FROM maven:3.8.1-openjdk-17 AS build

WORKDIR /ecommerce-platform-inventory-service

COPY pom.xml .

RUN mvn dependency:go-offline

COPY src /ecommerce-platform-inventory-service/src

RUN mvn package -DskipTests

FROM eclipse-temurin:17-jre

WORKDIR /ecommerce-platform-inventory-service

COPY --from=build /ecommerce-platform-inventory-service/target/*.jar ecommerce-platform-inventory-service.jar

EXPOSE 8085

RUN apt-get update && apt-get install -y curl

CMD ["java", "-jar", "ecommerce-platform-inventory-service.jar"]
