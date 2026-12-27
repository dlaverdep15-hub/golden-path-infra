# Reglas para agentes y personas

Plataforma del golden path: GKE, balanceador, Apigee y Gemini en Vertex AI.

Este repositorio usa **Spec-Driven Development con OpenSpec**. La especificación manda.

## Flujo obligatorio

1. Proponer: `openspec/changes/<cambio>/` con `proposal.md`, `specs/`, `design.md` y `tasks.md`.
2. Validar: `openspec validate --all --strict`.
3. Confirmar la especificación en un commit **antes** del código.
4. Implementar solo lo que piden las tareas y marcar cada una cuando se **verifique**.
5. Abrir un pull request. Nunca subir código directo a `main`.
6. Tras fusionar y comprobar, archivar con `openspec archive <cambio>`.

Si el código necesita algo que la especificación no dice, primero se cambia la especificación.

## Reglas del repositorio

- Los backends son privados y se consumen a través de Apigee.
- Toda identidad usa credenciales de corta duración.
- Cada recurso con costo tiene forma documentada de destruirlo.
