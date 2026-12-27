## Why

Backstage y el token del MCP aún requieren pasos manuales, y no hay dónde ver la auditoría.

## What Changes

- Un workflow manual despliega Backstage, Grafana y el token del MCP.
- Grafana muestra la auditoría de Cloud Logging del proyecto.

Fuera de alcance: publicar Grafana en internet y alertas.

## Capabilities

### New Capabilities
- `despliegue-aplicaciones`: entrega desde GitHub Actions.
- `auditoria-grafana`: consulta de la auditoría.

### Modified Capabilities

Ninguna.

## Impact

`terraform/`, `kubernetes/`, `.github/workflows/`, `scripts/`.
