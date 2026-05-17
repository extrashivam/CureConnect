# Multi-stage build
# Stage 1: Build the war file using Maven
FROM maven:3.8.6-openjdk-11 AS build
WORKDIR /app
COPY pom.xml .
# Download dependencies first for caching
RUN mvn dependency:go-offline -B
COPY src ./src
RUN mvn clean package -DskipTests

# Stage 2: Run Tomcat and serve the war file
FROM tomcat:9.0-jre11-slim
# Remove default webapps
RUN rm -rf /usr/local/tomcat/webapps/*
# Copy war file as ROOT.war to serve at context path "/"
COPY --from=build /app/target/*.war /usr/local/tomcat/webapps/ROOT.war
EXPOSE 8080
CMD ["catalina.sh", "run"]
