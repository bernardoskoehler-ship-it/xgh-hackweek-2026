# Build: compila e empacota o jar (os testes rodam no CI, não aqui).
FROM eclipse-temurin:21-jdk AS build
WORKDIR /app
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
RUN ./mvnw -B -q dependency:go-offline
COPY src/ src/
RUN ./mvnw -B -q package -DskipTests

# Execução: só o JRE e o jar, com usuário sem privilégios.
FROM eclipse-temurin:21-jre
WORKDIR /app
RUN useradd --system --uid 1001 nexus
COPY --from=build /app/target/nexus-*.jar app.jar
USER nexus
ENV TZ=America/Sao_Paulo
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
