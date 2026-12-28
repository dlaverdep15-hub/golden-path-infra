## Context

Clúster privado con endpoint DNS controlado por IAM.

## Goals / Non-Goals

**Goals:** entrega reproducible y auditoría consultable. **Non-Goals:** persistencia de Grafana.

## Decisions

1. Grafana como `ClusterIP`: se abre con `kubectl port-forward` desde Cloud Shell; no suma superficie ni costo.
2. Fuente de datos de Google Cloud Logging con Workload Identity; el panel se define como código.

## Risks / Trade-offs

- El complemento de la fuente de datos se descarga al arrancar: depende de la salida a internet.
- Roles `logging.viewer` y `logging.privateLogViewer`: ven toda la auditoría del proyecto.
