## Context

La etapa 2 (Banco Andino AI Gateway) pide autoservicio de modelos, agentes y MCP. Una plataforma que funcione permite demostrar el criterio del documento de arquitectura.

## Goals / Non-Goals

**Goals:** demostrar el recorrido con el menor número de piezas.

**Non-Goals:** Alta disponibilidad multirregión, ambientes productivos y datos reales.

## Decisions

- **GKE Autopilot.** Menos operación que Standard para una demostración.
- **Apigee de evaluación.** Dura 60 días y puede no tener las funciones más recientes; se declara.
- **Backstage en GKE.** Portal conocido de autoservicio con plantillas y catálogo.
- **Auth0 como emisor de tokens**, como pide el enunciado.

## Risks / Trade-offs

- El aprovisionamiento de Apigee es lento: crearlo primero.
- El crédito gratuito de GKE no cubre los nodos: definir presupuesto y alerta.
