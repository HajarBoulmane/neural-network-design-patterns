# Neural Network Design Patterns

Java 17 / Maven starter project for the ENSET Design Patterns assignment.

## Technologies
- Java 17
- Maven
- Spring Boot
- Spring AOP
- JUnit 5

## Planned patterns
1. Strategy — interchangeable activation functions
2. Adapter — integrate a legacy activation function
3. State — Construction, Training and Trained states
4. Observer — notify the dashboard when network state changes
5. Decorator — add layer functionality dynamically
6. AOP — centralized logging
7. AOP — centralized security
8. Builder — configure a network
9. Factory Method — create layers

## Requirements
- JDK 17+
- Maven 3.6+

## Build and test
```bash
mvn clean test
```

## Run
```bash
mvn spring-boot:run
```

The initial project is a compiling scaffold. Implement the neural-network model and patterns in the packages under `src/main/java`.
# neural-network-design-patterns
