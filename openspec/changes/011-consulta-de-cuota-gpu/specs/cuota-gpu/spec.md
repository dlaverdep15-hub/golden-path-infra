## ADDED Requirements

### Requirement: Cuota visible
El diagnóstico MUST mostrar la cuota de GPU sin crear recursos.

#### Scenario: Consulta
- **WHEN** se ejecuta `diagnostico`
- **THEN** muestra los límites de GPU del proyecto y la región
