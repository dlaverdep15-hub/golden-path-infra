## ADDED Requirements

### Requirement: Modo pausa
El flujo `destruir` MUST ofrecer un modo que elimine clúster, balanceadores, NAT y WAF, y conserve Apigee y las direcciones reservadas.

#### Scenario: Pausar
- **WHEN** se ejecuta `destruir` en modo `pausa` con la confirmación escrita
- **THEN** no quedan clúster, reglas de reenvío, router ni políticas de Cloud Armor, y las direcciones siguen reservadas
