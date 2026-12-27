## ADDED Requirements

### Requirement: Plan sin plataforma
El arranque SHALL crear el bucket de estado aunque falten los permisos de GKE o Apigee, y MUST fallar después indicando cuáles faltan.

#### Scenario: Faltan permisos
- **WHEN** la identidad no puede crear clústeres
- **THEN** el bucket queda creado y el arranque informa el permiso que falta

### Requirement: Identidades del portal
El despliegue SHALL crear una identidad por agente del portal y otra para el laboratorio, con cuota propia.

#### Scenario: Segunda ejecución
- **WHEN** el despliegue se repite
- **THEN** conserva las llaves existentes
