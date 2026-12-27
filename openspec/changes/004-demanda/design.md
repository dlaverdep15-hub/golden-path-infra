## Context

El Ingress de Backstage crea un balanceador fuera de Terraform, y los proxies desplegados impiden borrar el ambiente de Apigee.

## Decisions

- `destruir` borra el espacio de nombres `gp` y espera a que desaparezca el balanceador antes de `terraform destroy`.
- Luego retira los despliegues de proxies.
- Conserva estado, federación e imágenes.

## Risks / Trade-offs

- Crear la organización de Apigee tarda cerca de una hora: subir con al menos dos horas de margen.
- La organización de evaluación vence a los 60 días. Recrearla en el mismo proyecto no está probado.
