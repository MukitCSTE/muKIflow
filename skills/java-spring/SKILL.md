---
name: mukiflow-java-spring
description: Java / Kotlin with Spring Boot, Maven or Gradle, JUnit 5 - conventions, testing and safe data access.
---

1. Build and test with the wrapper the repo uses (`./mvnw verify` or `./gradlew check`).
2. Spring: constructor injection, @Transactional at service level, DTOs at the API edge, Bean Validation, @ControllerAdvice for errors.
3. Data: Spring Data/JPA with explicit fetch plans, Flyway/Liquibase migrations, no N+1 (check generated SQL).
4. Tests: JUnit 5 + AssertJ + Mockito; @WebMvcTest/@DataJpaTest slices; Testcontainers for integration.
5. Keep dependency versions in the BOM/version catalog; no new framework without the playbook saying so.
