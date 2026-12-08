FROM maven:3.8.1-openjdk-17 AS build

WORKDIR /ecommerce-platform-product-service

COPY pom.xml .

RUN mvn dependency:go-offline

COPY src /ecommerce-platform-product-service/src

RUN mvn package -DskipTests

FROM eclipse-temurin:17-jre

WORKDIR /ecommerce-platform-product-service

COPY --from=build /ecommerce-platform-product-service/target/*.jar ecommerce-platform-product-service.jar

EXPOSE 8082

RUN apt-get update && apt-get install -y curl

CMD ["java", "-jar", "ecommerce-platform-product-service.jar"]
