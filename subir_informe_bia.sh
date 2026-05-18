#!/bin/bash

# ============================================================
#  Script: subir_informe_bia.sh
#  Sube el informe de reiteratividad a un nuevo repo en GitHub
#  Requisitos: git + GitHub CLI (gh) instalados
# ============================================================

set -e

# ---------- CONFIGURACIÓN — edita estos valores ----------
REPO_NAME="informe-reiteratividad-2026"
REPO_DESC="Informe de Reiteratividad de Fallas de Energía 2026 — Bia Energy CX Front"
ARCHIVO_HTML="informe_reiteratividad_2026.html"
VISIBILIDAD="private"   # "private" o "public"
# ---------------------------------------------------------

echo ""
echo "🔷 Bia Energy — Subida automática a GitHub"
echo "==========================================="

# 1. Verificar dependencias
echo ""
echo "▶ Verificando dependencias..."

if ! command -v git &> /dev/null; then
  echo "❌ Git no está instalado. Descárgalo en: https://git-scm.com"
  exit 1
fi

if ! command -v gh &> /dev/null; then
  echo "❌ GitHub CLI no está instalado. Descárgalo en: https://cli.github.com"
  exit 1
fi

echo "✅ Git: $(git --version)"
echo "✅ GitHub CLI: $(gh --version | head -1)"

# 2. Verificar autenticación
echo ""
echo "▶ Verificando sesión de GitHub..."
if ! gh auth status &> /dev/null; then
  echo "⚠️  No estás autenticado. Iniciando login..."
  gh auth login
fi
echo "✅ Sesión activa"

# 3. Verificar que el archivo HTML existe
echo ""
echo "▶ Buscando archivo HTML..."
if [ ! -f "$ARCHIVO_HTML" ]; then
  echo "❌ No se encontró '$ARCHIVO_HTML' en la carpeta actual."
  echo "   Asegúrate de ejecutar este script en la misma carpeta donde está el HTML."
  exit 1
fi
echo "✅ Archivo encontrado: $ARCHIVO_HTML"

# 4. Crear carpeta del proyecto
echo ""
echo "▶ Preparando repositorio local..."
mkdir -p "$REPO_NAME"
cp "$ARCHIVO_HTML" "$REPO_NAME/index.html"

# Crear README
cat > "$REPO_NAME/README.md" << EOF
# Informe de Reiteratividad 2026 — Bia Energy

Informe interactivo de análisis de fallas de energía para clientes Bia Energy, correspondiente al período enero–abril 2026.

## Contenido

- **Resumen general** — KPIs, fallas por mes, distribución por operador y tipo
- **Ranking de empresas** — Top 20 reiterativas con clasificación de responsabilidad
  - Casos reclamables ante el Operador de Red (64 casos)
  - Gestión interna Bia / cliente (27 casos)
  - Errores de clasificación identificados (5 casos)
- **Calidad de Energía** — Diagnóstico técnico y marco regulatorio (CREG 024/2005, CREG 070/1998)
- **Plan de Acción** — 5 fases con checkboxes interactivos
- **Matriz de Riesgo** — Clasificación crítico / moderado / bajo

## Datos

- **Registros analizados:** 607
- **Período:** Enero – Abril 2026
- **Empresas reiterativas (≥3 fallas):** 53
- **Fuente:** Sistema de gestión CX Front — Bia Energy

## Uso

Abrir \`index.html\` en cualquier navegador. No requiere servidor ni dependencias externas.

---
*Bia Energy · CX Front · Uso interno*
EOF

cd "$REPO_NAME"
git init
git add .
git commit -m "feat: informe reiteratividad 2026 — 607 registros ene-abr"

# 5. Crear repo en GitHub y subir
echo ""
echo "▶ Creando repositorio en GitHub..."
gh repo create "$REPO_NAME" \
  --description "$REPO_DESC" \
  --$VISIBILIDAD \
  --source=. \
  --remote=origin \
  --push

# 6. Obtener URL
echo ""
REPO_URL=$(gh repo view --json url -q ".url")
echo "============================================="
echo "✅ ¡Repositorio creado y subido exitosamente!"
echo ""
echo "   🔗 URL: $REPO_URL"
echo ""

# 7. Opcional: activar GitHub Pages
read -p "   ¿Activar GitHub Pages para verlo como web? (s/n): " PAGES
if [[ "$PAGES" == "s" || "$PAGES" == "S" ]]; then
  gh api \
    --method POST \
    -H "Accept: application/vnd.github+json" \
    /repos/$(gh repo view --json nameWithOwner -q ".nameWithOwner")/pages \
    -f source='{"branch":"main","path":"/"}' 2>/dev/null || \
  gh repo edit --enable-pages 2>/dev/null || true

  PAGES_URL="https://$(gh api user -q '.login').github.io/$REPO_NAME"
  echo "   🌐 GitHub Pages: $PAGES_URL"
  echo "   (puede tardar 1-2 minutos en activarse)"
fi

echo ""
echo "============================================="
cd ..
