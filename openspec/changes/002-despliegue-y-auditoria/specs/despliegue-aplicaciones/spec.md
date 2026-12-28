## ADDED Requirements

### Requirement: Despliegue sin pasos locales
El despliegue de Backstage, Grafana y el token del MCP SHALL ejecutarse desde GitHub Actions y MUST tomar los secretos de GitHub, sin escribirlos en el repositorio ni en los registros.

#### Scenario: Falta un secreto
- **WHEN** un secreto requerido está vacío
- **THEN** el workflow falla antes de tocar el clúster
