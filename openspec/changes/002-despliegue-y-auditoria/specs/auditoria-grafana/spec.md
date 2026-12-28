## ADDED Requirements

### Requirement: Auditoría visible y privada
Grafana SHALL mostrar los registros de auditoría del proyecto con una identidad de solo lectura y sin llaves, y MUST NOT quedar expuesto a internet.

#### Scenario: Acceso a la consola
- **WHEN** alguien sin acceso IAM al clúster intenta abrir Grafana
- **THEN** no existe una ruta para llegar
