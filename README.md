# golden-path-infra

Plataforma de la demostración de la etapa 2: GKE Autopilot, Apigee delante de Gemini (Vertex AI) y del MCP de GitHub, y balanceador HTTPS. Especificación en `openspec/`.

```
Cliente ── token Auth0 ──> Balanceador HTTPS ──PSC──> Apigee ──(identidad gp-apigee)──> Vertex AI
                                                        └──(token en KVM cifrado)────> MCP de GitHub (solo lectura)
Usuario ──> Ingress HTTPS ──> Backstage en GKE (nodos privados)
```

## Puesta en marcha (todo desde GitHub Actions)

1. Secretos del repositorio: `WIF_PROVIDER` y `WIF_SERVICE_ACCOUNT`.
2. Workflow `arranque` (rama `arranque`): APIs, estado y registro de imágenes.
3. Tenant de Auth0 con una API `https://ai-gateway.demo`; variables `AUTH0_DOMAIN` y `AUTH0_AUDIENCE`.
4. Fusionar en `main` y lanzar `ci` manualmente para aplicar. Apigee tarda cerca de una hora.
5. Token de GitHub para el MCP: `scripts/token-github.sh`.

## Destrucción

Workflow `destroy` (con aprobación). **Fecha límite: destruir antes de 30 días** desde el primer apply. Para no dejar nada facturable, borrar además el proyecto.

## Costo

Apigee de evaluación no se cobra durante 60 días. Sí se cobran GKE Autopilot (pods), balanceadores, NAT y tokens de Gemini. Medir en la calculadora de Google antes de dejarlo encendido.

## Límites declarados

- Evaluación de Apigee: sin SLA y con vencimiento.
- Modelo en endpoint `global`: no fija residencia de datos; para producción usar endpoint regional.
- Sin Model Armor en esta versión.
- "Solo la pasarela invoca el modelo" se cumple entre identidades de carga; los propietarios del proyecto conservan acceso.
- Declaración de IA: código y documentación generados con Claude; el autor debe revisarlos.
