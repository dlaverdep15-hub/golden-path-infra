## Why

La demostración no tiene tenant de Auth0. El diseño objetivo lo mantiene, pero el prototipo necesita otro emisor. Además, cada agente debe tener identidad propia y sus llamadas deben quedar registradas.

## What Changes

- Si no hay Auth0 configurado, Apigee emite y valida los tokens (`client_credentials`).
- Con Auth0 configurado, Apigee valida los JWT contra el tenant.
- Cada llamada registra agente, modelo y tokens en Cloud Logging y se ve en Grafana.

Fuera de alcance: delegación de usuario en el modo sin Auth0.

## Capabilities

### New Capabilities
- `identidad-de-agentes`: emisor de tokens, identidad y registro por agente.

### Modified Capabilities

Ninguna.

## Impact

`apigee/`, `scripts/desplegar-proxies.sh`, `terraform/iam.tf`, tablero de Grafana. Reemplaza, solo en el prototipo, la exigencia de Auth0 del cambio 001.
