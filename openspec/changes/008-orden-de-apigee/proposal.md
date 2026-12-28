## Why

El primer `apply` falló: el mapa cifrado se escribe en el runtime de Apigee y se intentó crear antes de que el ambiente estuviera conectado a la instancia.

## What Changes

- El mapa cifrado se crea después de conectar el ambiente.

## Capabilities

### New Capabilities
- `aprovisionamiento-ordenado`: un despliegue desde cero termina en una sola ejecución.

## Impact

Solo cambia el orden en Terraform. No agrega recursos ni permisos.
