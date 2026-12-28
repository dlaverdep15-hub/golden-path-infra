## ADDED Requirements

### Requirement: Las reglas web se evalúan antes del límite
El WAF MUST evaluar las reglas de ataques conocidos antes de la regla de límite por IP.

#### Scenario: Ataque dentro del límite
- **WHEN** una IP que no excede el límite envía un patrón de Log4Shell
- **THEN** recibe 403

### Requirement: Tokens de la pasarela
El agente de servicio de Apigee MUST poder emitir tokens de `gp-apigee` y de ninguna otra identidad.

#### Scenario: Llamada al modelo
- **WHEN** un proxy llama a Vertex AI o a Model Armor
- **THEN** se autentica como `gp-apigee`
