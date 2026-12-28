## ADDED Requirements

### Requirement: Despliegue completo en una ejecución
La plataforma MUST crear los recursos del runtime de Apigee solo cuando el ambiente esté conectado a la instancia.

#### Scenario: Despliegue desde cero
- **WHEN** se ejecuta `subir` sobre un proyecto sin recursos
- **THEN** el mapa cifrado se crea después de la conexión y la ejecución termina sin errores
