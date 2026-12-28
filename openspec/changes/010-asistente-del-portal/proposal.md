## Why

El asistente y las skills del portal consumen más tokens y tardan más que el valor por defecto del balanceador.

## What Changes

- Cuota por hora de 500000 tokens para las identidades del portal.
- Tiempo de espera del balanceador del portal de 180 segundos.
- El diagnóstico prueba el asistente y una skill dentro del pod.

## Capabilities

### New Capabilities
- `asistente-desplegado`: límites y verificación del asistente.

## Impact

Identidades del portal, Ingress de Backstage y workflow `diagnostico`.
