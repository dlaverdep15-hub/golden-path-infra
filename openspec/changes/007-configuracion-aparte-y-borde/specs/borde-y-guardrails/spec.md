## ADDED Requirements

### Requirement: Límite en el borde
El balanceador de la API MUST limitar las peticiones por IP de origen.

#### Scenario: Exceso de peticiones
- **WHEN** una IP supera 300 peticiones por minuto
- **THEN** recibe 429 sin llegar a Apigee

### Requirement: Reglas web en observación
El WAF SHALL evaluar reglas OWASP en modo de vista previa mientras no se midan los falsos positivos.

#### Scenario: Patrón de inyección SQL
- **WHEN** llega una petición que coincide con la regla
- **THEN** queda registrada y no se bloquea

### Requirement: Permiso para revisar contenido
La identidad de la pasarela MUST poder usar Model Armor y ninguna otra carga lo necesita.

#### Scenario: Despliegue del proxy
- **WHEN** Apigee consulta la plantilla
- **THEN** la llamada se autoriza con la identidad `gp-apigee`

### Requirement: Configuración de Apigee fuera de este repositorio
Este repositorio MUST NOT desplegar proxies ni cuotas.

#### Scenario: Apply
- **WHEN** se aplica la plataforma
- **THEN** no se importa ningún proxy
