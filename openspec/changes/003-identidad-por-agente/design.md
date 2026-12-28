## Context

El flujo objetivo es: el agente pide un token al emisor y lo presenta a la pasarela.

## Goals / Non-Goals

**Goals:** el mismo flujo con y sin Auth0. **Non-Goals:** simular Auth0.

## Decisions

1. Apigee como emisor OAuth 2.0 en el prototipo: cada aplicación ya tiene client_id y secreto, sin servicios nuevos.
2. El resto del proxy no cambia: producto y cuota se resuelven por client_id en ambos modos.

## Risks / Trade-offs

- El emisor propio no federa usuarios ni empleados: en producción se usa Auth0.
