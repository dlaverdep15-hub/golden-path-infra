## Decisiones

- Las reglas OWASP quedan en vista previa porque los prompts con código (el revisor de IaC) generan falsos positivos.
- La regla de Log4Shell (cve-canary) sí bloquea.
- Orden: `subir` aquí, `desplegar` en `golden-path-apigee`, `aplicaciones` aquí.

## Riesgos

- Sin probar contra GCP. La regla de Model Armor exige que la región de la plantilla sea la de Apigee.
