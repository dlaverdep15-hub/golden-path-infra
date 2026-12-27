## ADDED Requirements

### Requirement: Escaneo de seguridad homogéneo
El pipeline SHALL ejecutar Checkov, Trivy, KICS y Gitleaks sobre el historial completo en cada pull request, y MUST fallar ante un hallazgo alto o un secreto.

#### Scenario: Secreto en el historial
- **WHEN** un commit contiene una credencial
- **THEN** el pipeline falla

### Requirement: Políticas sobre el plan
El pipeline SHALL evaluar el plan con Conftest y MUST impedir ingreso abierto a internet, buckets públicos, eliminación de buckets y recursos sin etiquetas.

#### Scenario: Puerto abierto
- **WHEN** el plan abre el ingreso a 0.0.0.0/0
- **THEN** el pipeline falla antes de aplicar
