## Context

`cordillera-infra` ya usa Checkov, Trivy, KICS y Gitleaks con versiones fijadas.

## Decisions

Un flujo reutilizable `_security.yml` con las mismas versiones y umbrales. Alternativa descartada: un repositorio central de flujos, porque dos repositorios son privados y complica el acceso.

## Risks

Los escáneres nuevos pueden reportar hallazgos previos. Se corrigen o se justifican en línea.
