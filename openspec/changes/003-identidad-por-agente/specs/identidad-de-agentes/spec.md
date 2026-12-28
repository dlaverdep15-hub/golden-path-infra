## ADDED Requirements

### Requirement: Emisor de tokens configurable
La pasarela SHALL validar un token en cada llamada. Con `AUTH0_DOMAIN` definido MUST validar el JWT contra el tenant; sin él MUST validar un token emitido por Apigee.

#### Scenario: Agente sin Auth0
- **WHEN** un agente presenta sus credenciales en `/oauth/token`
- **THEN** recibe un token de vida máxima de 30 minutos

#### Scenario: Sin token
- **WHEN** se llama a un modelo sin token válido
- **THEN** responde 401

### Requirement: Registro por agente
Cada llamada a un modelo o MCP SHALL registrar la aplicación, el client_id y el resultado, y MUST NOT registrar prompts, respuestas ni tokens de acceso.

#### Scenario: Consulta de auditoría
- **WHEN** un agente llama a un modelo
- **THEN** Grafana muestra qué agente fue y cuántos tokens usó
