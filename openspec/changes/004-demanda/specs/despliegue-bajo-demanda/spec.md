## ADDED Requirements

### Requirement: Subida manual
La plataforma SHALL crearse solo al lanzar `subir` desde `main`.

#### Scenario: Fusión a main
- **WHEN** se fusiona un pull request
- **THEN** no se crea ningún recurso

### Requirement: Destrucción confirmada
El workflow `destruir` MUST exigir la palabra `DESTRUIR` y ejecutarse desde `main`, y SHALL retirar los recursos creados fuera de Terraform antes de destruir.

#### Scenario: Confirmación errada
- **WHEN** la confirmación no coincide
- **THEN** no se borra nada

#### Scenario: Plataforma a medio crear
- **WHEN** el clúster o los proxies no existen
- **THEN** el workflow continúa con la destrucción
