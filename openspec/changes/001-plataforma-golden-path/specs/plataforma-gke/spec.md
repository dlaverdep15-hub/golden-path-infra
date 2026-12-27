## ADDED Requirements

### Requirement: Clúster privado
Los nodos MUST NOT tener IP pública y las cargas SHALL usar Workload Identity.

#### Scenario: Sin llaves
- **WHEN** un pod llama a una API de Google
- **THEN** se autentica sin archivos de llave

### Requirement: Entrada única
El portal SHALL exponerse por HTTPS a través de un balanceador.

#### Scenario: Acceso
- **WHEN** un usuario abre el portal
- **THEN** la conexión usa TLS
