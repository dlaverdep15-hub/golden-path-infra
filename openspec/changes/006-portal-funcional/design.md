## Context

Crear el bucket solo necesita `storage.admin`; GKE y Apigee necesitan roles que concede el dueño del proyecto.

## Decisions

Un script idempotente crea producto, aplicación y llave por identidad. El secreto de cada llave se genera al desplegar y no queda en el repositorio.

## Risks

Sin ambiente, el script solo se prueba contra una API simulada.
