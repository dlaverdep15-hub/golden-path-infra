## ADDED Requirements

### Requirement: Consumo gobernado
Todo llamado a un modelo o MCP MUST pasar por Apigee con un token de Auth0 validado.

#### Scenario: Sin token
- **WHEN** se llama al proxy sin token
- **THEN** responde 401

### Requirement: Cuota por consumidor
Cada aplicación consumidora SHALL tener una cuota de tokens.

#### Scenario: Cuota agotada
- **WHEN** un consumidor supera su cuota
- **THEN** recibe 429

### Requirement: Modelo sin acceso directo
Solo la identidad de la pasarela MUST poder invocar el modelo en Vertex AI.

#### Scenario: Acceso directo
- **WHEN** otra identidad invoca Vertex AI
- **THEN** recibe 403
