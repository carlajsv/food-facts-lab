"""
Primer contacto con DuckDB.
Objetivo: cargar un CSV, hacer queries, y entender cómo funciona.
"""
import duckdb

# 1. Conectar (o crear) un archivo .duckdb
#    Si no existe, lo crea. Si existe, abre el que hay.
con = duckdb.connect("food_facts.duckdb")

print("✅ Conectado a food_facts.duckdb")

# 2. Crear una tabla leyendo el CSV directamente
#    Esto es DuckDB siendo mágico: lee el CSV sin cargarlo a memoria primero.
con.execute("""
    CREATE OR REPLACE TABLE products AS
    SELECT * FROM read_csv_auto('data/raw/products_mock.csv')
""")

print("✅ Tabla 'products' creada")

# 3. Query simple
result = con.execute("SELECT COUNT(*) AS total FROM products").fetchone()
print(f"📊 Total productos: {result[0]}")

# 4. Query con agregación
print("\n📊 Productos por país:")
rows = con.execute("""
    SELECT country, COUNT(*) AS n_products
    FROM products
    GROUP BY country
    ORDER BY n_products DESC
""").fetchall()

for country, n in rows:
    print(f"  {country}: {n}")

# 5. Cerrar conexión
con.close()