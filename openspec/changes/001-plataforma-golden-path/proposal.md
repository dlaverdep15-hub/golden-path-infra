## Why

La etapa 2 (Banco Andino AI Gateway) pide autoservicio de modelos, agentes y MCP. Una plataforma que funcione permite demostrar el criterio del documento de arquitectura.

## What Changes

- Clúster GKE Autopilot para Backstage y las herramientas.
- Apigee como puerta única hacia Gemini en Vertex AI y los servidores MCP.
- Identidades de corta duración y destrucción documentada.

Fuera de alcance: Alta disponibilidad multirregión, ambientes productivos y datos reales.

## Capabilities

### New Capabilities
- `plataforma-gke`: clúster y entrada de la plataforma.
- `pasarela-ia`: Apigee delante de modelos y herramientas.
- `costo-y-limpieza`: control del gasto de la demostración.

### Modified Capabilities

Ninguna.

## Impact

Repositorio `golden-path-infra`.
