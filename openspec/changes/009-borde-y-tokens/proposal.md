## Why

Las pruebas contra el endpoint mostraron dos fallos: el WAF no evaluaba sus reglas (el límite por IP, con prioridad menor, permitía antes) y Apigee no podía emitir tokens de la identidad de la pasarela.

## What Changes

- El límite por IP pasa a evaluarse después de las reglas web.
- El agente de Apigee puede emitir tokens solo de `gp-apigee`.

## Capabilities

### New Capabilities
- `borde-y-tokens`: orden de evaluación del borde e identidad de la pasarela.

## Impact

Un permiso nuevo, sobre una sola cuenta de servicio.
