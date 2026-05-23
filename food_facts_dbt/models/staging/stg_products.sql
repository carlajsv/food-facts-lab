-- Staging: limpieza ligera de products
-- - Renombra columnas a snake_case (ya están, pero documentamos la práctica)
-- - Cast explícito de tipos
-- - Normalización de valores (mayúsculas, trims)

with source as (
    select * from {{ source('raw', 'products') }}
),

renamed as (
    select
        cast(product_id as integer)        as product_id,
        trim(name)                          as product_name,
        trim(brand)                         as brand_name,
        upper(country)                      as country_code,
        lower(category)                     as category,
        lower(nutri_score)                  as nutri_score,
        cast(price_eur as decimal(10, 2))  as price_eur
    from source
)

select * from renamed