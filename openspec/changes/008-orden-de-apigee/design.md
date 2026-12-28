## Decisiones

- `depends_on` explícito: la dependencia existe en ejecución y Terraform no puede deducirla de las referencias.

## Riesgos

- El agente de conexión puede tardar en reportar; si reaparece el error, se vuelve a ejecutar el despliegue (es idempotente).
