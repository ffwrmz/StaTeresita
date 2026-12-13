# Integración continua (DEF-05)

**Workflow:** `.github/workflows/ci.yml` (en la raíz del repositorio, porque la app está en la carpeta `StaTeresita/`).

**Cuándo corre:** en cada push y pull request a `main` y `mejoras-ajustes`.

**Qué valida:**
| Paso | Qué revisa | Si falla |
|---|---|---|
| `npm ci` | Que las dependencias se instalen exactamente como en `package-lock.json` | Dependencia rota o lockfile desactualizado |
| `npx tsc --noEmit` | Que todo el código TypeScript compile sin errores de tipos (0 errores) | Un cambio rompe tipos o llamadas entre archivos |
| Lint | *Pendiente:* ESLint no está instalado; el paso está comentado en el workflow | — |

**Qué NO valida (y cómo se cubre):**
- Las **68 pruebas SQL** necesitan la base de Supabase con sus datos y usuarios; no corren en GitHub. Se ejecutan en
  Supabase > SQL Editor después de cada cambio en la base (ver [../pruebas/](../pruebas/)).
- El funcionamiento en el teléfono: checklist de [../aceptacion/](../aceptacion/).

**Evidencia:** [Pegar enlace o captura de una ejecución en verde: GitHub > pestaña Actions > CI]
