# 🧪 food-facts-lab — Handoff de Sesión

> **Proyecto personal de preparación para la entrevista de Aily Labs**
> Pipeline E2E practicando el "DuckStack" de Aily: API → S3 → DuckDB + dbt → FastAPI
> **Última sesión:** Sábado 23 de mayo de 2026
> **Fuente de datos elegida:** Open Food Facts (productos alimentarios reales)

---

## 📊 Estado del proyecto

```
FASE 1: DuckDB + dbt              ✅ Funcional (mart pendiente, no urgente)
FASE 2: AWS S3 + Python limpio    🟡 Infra lista, falta código Python
FASE 3: pytest                    ⬜ Pendiente
FASE 4: Airflow                   ⬜ Pendiente
FASE 5: FastAPI + SQLModel        ⬜ Pendiente
```

---

## ✅ Lo que ya está hecho

### Stack local
- DuckDB instalado vía `uv add duckdb`
- Archivo `food_facts.duckdb` creado en la raíz del proyecto
- Tabla `products` cargada con 10 productos mock (desde `data/raw/products_mock.csv`)
- Proyecto dbt inicializado en `food_facts_dbt/`
- Estructura por capas configurada: `staging` (view), `intermediate` (view), `marts` (table)
- Source `raw.products` documentado en `models/staging/_sources.yml`
- Modelo `stg_products` ejecutado con éxito (vista en `main.stg_products`)
- `dbt debug` y `dbt run` funcionando

### Stack cloud
- Cuenta AWS Free Tier creada
- **Budget alarms configuradas** (zero-spend + 5 EUR de red de seguridad)
- Usuario IAM `food-facts-lab-dev` creado con policy `AmazonS3FullAccess`
- Access Keys generadas (guardadas en gestor de contraseñas)
- AWS CLI instalado y configurado en Mac (`brew install awscli`)
- Región por defecto: `eu-west-1` (Irlanda)
- Bucket creado: **`csv-food-facts-lab-dev`**
- Primer archivo subido: `s3://csv-food-facts-lab-dev/raw/products_mock.csv`

---

## 📁 Estructura del proyecto (estado actual)

```
food-facts-lab/
├── .venv/                          ← gestionado por uv (no va a Git)
├── .python-version                 ← Python 3.13
├── pyproject.toml                  ← dependencias del proyecto
├── uv.lock                         ← lockfile reproducible
├── .gitignore
├── README.md
├── 01_explore_duckdb.py            ← primer script de exploración DuckDB
├── food_facts.duckdb               ← BBDD local (no va a Git)
├── data/
│   └── raw/
│       └── products_mock.csv       ← 10 productos mock
└── food_facts_dbt/                 ← proyecto dbt
    ├── dbt_project.yml             ← config (materializaciones por capa)
    ├── README.md
    ├── analyses/
    ├── macros/
    ├── models/
    │   ├── staging/
    │   │   ├── _sources.yml        ← define source 'raw.products'
    │   │   └── stg_products.sql    ← primer modelo (view)
    │   ├── intermediate/           ← vacío, pendiente
    │   └── marts/                  ← vacío, pendiente
    ├── seeds/
    ├── snapshots/
    └── tests/
```

---

## 🧠 Conceptos clave aprendidos hoy

### Ecosistema Python moderno
| Concepto | Qué es |
|---|---|
| **PyPI** | Repositorio público de librerías Python (pypi.org) |
| **pip** | Gestor de paquetes clásico de Python |
| **uv** | Gestor moderno escrito en Rust — 10-100x más rápido que pip |
| **venv** | Entorno aislado por proyecto (carpeta `.venv/`) |
| **pyproject.toml** | Config del proyecto + dependencias deseadas (con rangos) |
| **uv.lock** | Lockfile automático con versiones exactas + hashes |

### Comando `python -m`
- `-m <modulo>` significa "ejecuta esta librería instalada como programa"
- Solo funciona si el módulo tiene un `__main__.py` interno
- La librería Python `duckdb` NO tiene `-m`, necesita CLI standalone (`brew install duckdb`)

### DuckDB
- Motor SQL columnar embebido (no servidor, no cluster)
- Un archivo `.duckdb` = base de datos completa
- Sintaxis SQL prácticamente idéntica a Snowflake
- `read_csv_auto()`, `read_json()`, `read_parquet()` para leer archivos directamente
- Soporta `read_parquet('s3://...')` con extensión `httpfs`

### dbt + DuckDB
- Solo cambia el **adapter** (`dbt-duckdb` vs `dbt-snowflake`)
- Mismo SQL, mismo `{{ ref() }}`, mismos tests, misma estructura
- `profiles.yml` vive en `~/.dbt/` (global)
- `dbt_project.yml` vive dentro del proyecto

### AWS — equivalencias con tu mundo Azure
| AWS | Azure (lo que ya sabes) |
|---|---|
| AWS Account | Subscription |
| IAM User | User / Service Principal |
| IAM Policy | RBAC role definition |
| Access Key + Secret | Service Principal credentials |
| S3 | Azure Blob Storage |
| Bucket | Container |
| S3 prefix (`raw/`) | Blob prefix |
| `eu-west-1` | West Europe |

---

## 🛠️ Cheat sheet de comandos

### Entorno Python
```bash
# Activar venv (opcional si usas uv run)
source .venv/bin/activate

# Añadir dependencia
uv add <paquete>

# Ejecutar algo dentro del venv sin activarlo
uv run python script.py
uv run dbt --version

# Sincronizar desde uv.lock (en otra máquina)
uv sync
```

### DuckDB (Python)
```bash
# Ejecutar script
uv run python 01_explore_duckdb.py

# Query rápida desde terminal
uv run python -c "
import duckdb
con = duckdb.connect('food_facts.duckdb')
print(con.execute('SHOW TABLES').fetchall())
"
```

### dbt
```bash
cd food_facts_dbt

uv run dbt debug              # verificar conexión
uv run dbt run                # ejecutar todos los modelos
uv run dbt run --select stg_products   # ejecutar uno solo
uv run dbt test               # ejecutar tests
uv run dbt docs generate      # generar documentación
uv run dbt docs serve         # ver docs en navegador
```

### AWS CLI
```bash
# Verificar conexión
aws sts get-caller-identity

# Listar buckets
aws s3 ls

# Listar contenido de un bucket
aws s3 ls s3://csv-food-facts-lab-dev/

# Subir archivo
aws s3 cp <local-file> s3://csv-food-facts-lab-dev/<path>/

# Descargar archivo
aws s3 cp s3://csv-food-facts-lab-dev/<path>/<file> ./<local-name>

# Borrar archivo
aws s3 rm s3://csv-food-facts-lab-dev/<path>/<file>
```

---

## 🔐 Recordatorios de seguridad (IMPORTANTES)

### ⚠️ Pendiente urgente
- [ ] **Rotar contraseña de Snowflake** del proyecto `tcph_project` (apareció en texto plano en `profiles.yml`)
- [ ] Migrar Snowflake a key-pair auth o variables de entorno

### Configuración actual
- AWS Access Keys guardadas en gestor de contraseñas + `~/.aws/credentials`
- Budget alarms activos (zero-spend + 5 EUR)
- `.gitignore` debe excluir: `.venv/`, `*.duckdb`, `*.duckdb.wal`, `.env`, `.DS_Store`
- **NUNCA** commit de `~/.aws/credentials` ni de `profiles.yml`

### Buenas prácticas que ya aplicas
- Usuario IAM con permisos limitados (no root)
- Free Tier con alarmas de coste
- Una sola región (`eu-west-1`) para todo el proyecto

---

## 📋 Próxima sesión — Plan detallado

### Objetivo
Continuar **Fase 2**: traer datos reales de Open Food Facts y montar el flujo Python limpio.

### Pasos previstos

**1. Explorar la API de Open Food Facts**
- Endpoint base: `https://world.openfoodfacts.org/api/v2/product/<barcode>.json`
- Ejemplo: https://world.openfoodfacts.org/api/v2/product/3017624010701.json (Nutella)
- Familiarizarse con el JSON: campos, NULLs, estructura anidada

**2. Script de ingestion en Python**
- `ingestion/fetch_openfoodfacts.py`
- Llamar API con `requests` o `httpx`
- Manejar errores (timeout, 404, 500)
- Type hints en todas las funciones

**3. Validación con Pydantic (concepto NUEVO)**
- Definir modelos Pydantic para el response esperado
- Validar que los campos críticos existen y tienen el tipo correcto
- Manejar campos opcionales con `Optional[...]`

**4. Subir a S3 con boto3**
- Instalar: `uv add boto3`
- Usar credenciales automáticas (boto3 lee `~/.aws/credentials`)
- Guardar como JSON en `s3://csv-food-facts-lab-dev/raw/openfoodfacts/<barcode>.json`

**5. Hacer que DuckDB lea de S3**
- Instalar extensión `httpfs` en DuckDB
- Configurar credenciales en DuckDB (o que herede de AWS CLI)
- Query: `SELECT * FROM read_json('s3://csv-food-facts-lab-dev/raw/openfoodfacts/*.json')`

**6. Modelo dbt sobre datos reales**
- Actualizar source para apuntar a S3
- Nuevo `stg_openfoodfacts.sql` que limpie el JSON anidado
- Mart de ejemplo: top marcas por país, distribución de Nutri-Score

### Prep opcional entre sesiones
- Echar un ojo al JSON de OFF en el navegador (sin código, solo familiarizarse)
- Pensar qué barcodes o categorías quieres usar como dataset inicial
- (Si te apetece) hacer `git init` y subir lo de hoy a GitHub privado

---

## 🚧 Pendiente de Fase 1 (no urgente)

- [ ] Crear primer mart (`marts/mart_products_by_country.sql`)
- [ ] Añadir tests dbt al `stg_products` (`not_null`, `unique`, `accepted_values`)
- [ ] `dbt docs generate` + `dbt docs serve` para ver el DAG
- [ ] Decidir si lo cerramos antes de Fase 2 o lo dejamos así

---

## 🐛 Errores conocidos y soluciones

| Error | Causa | Solución |
|---|---|---|
| `'duckdb' is a package and cannot be directly executed` | La librería Python no tiene `__main__.py` | Usar CLI standalone: `brew install duckdb` |
| `Catalog Error: Table with name products does not exist!` | dbt apunta a otro `.duckdb` distinto | Verificar `path` en `~/.dbt/profiles.yml` |
| `BucketAlreadyExists` | Nombre de bucket ya tomado globalmente | Cambiar nombre, añadir nombre/fecha |
| `The user-provided path X does not exist` | No estás en la carpeta correcta | `pwd` y `cd` a la raíz del proyecto |
| `uv init <nombre>` crea carpeta anidada si ya estás dentro | Comportamiento normal de `uv init` | Usar `uv init` (sin nombre) si estás dentro |

---

## 📦 Dependencias actuales (`pyproject.toml`)

```toml
[project]
name = "food-facts-lab"
version = "0.1.0"
requires-python = ">=3.13"
dependencies = [
    "dbt-core>=1.10.0",
    "dbt-duckdb>=1.10.0",
    "duckdb>=1.4.0",
]
```

### Dependencias que se añadirán en Fase 2
- `boto3` (cliente AWS)
- `pydantic` (validación de datos)
- `httpx` o `requests` (cliente HTTP)
- `python-dotenv` (opcional, para variables de entorno)

---

## 🎯 Conexión con la entrevista de Aily

### Lo que ya puedes contar en la entrevista
- *"He montado un stack DuckDB + dbt local replicando lo que hacéis vosotros — el adapter es lo único que cambia frente a Snowflake."*
- *"Usé `uv` y `pyproject.toml` para gestionar dependencias modernamente."*
- *"Configuré AWS desde cero con principio de least-privilege y budget alarms."*

### Lo que vas a poder contar al terminar Fase 2
- Pipeline E2E real: API → validación Pydantic → S3 → DuckDB
- Manejo de datos sucios reales (OFF tiene MUCHOS NULLs)
- Lectura directa de DuckDB desde S3 sin carga intermedia

---

## 💬 Prompt sugerido para empezar la próxima sesión

```
Hola, retomamos el proyecto food-facts-lab donde lo dejamos.

Tengo la Fase 1 (DuckDB + dbt) funcional y la Fase 2 con la infra cloud
montada (AWS, bucket S3 csv-food-facts-lab-dev, AWS CLI configurado).

Hoy quiero continuar con la Fase 2: traer datos reales de Open Food Facts,
validarlos con Pydantic, subirlos a S3 y hacer que DuckDB los lea desde allí.

(Adjunto el handoff markdown con todo el contexto)
```

Luego adjunta este mismo archivo y tienes contexto completo en 1 turno.

---

*Documento generado el 23 de mayo de 2026 · food-facts-lab*
