WITH products AS (

    SELECT *
    FROM {{ ref('stg_openfoodfacts') }}

),

aggregated AS (

    SELECT
        nutrition_grade,
        COUNT(*) AS product_count,
        COUNT(DISTINCT brands) AS brand_count

    FROM products

    WHERE nutrition_grade IS NOT NULL

    GROUP BY nutrition_grade

)

SELECT *
FROM aggregated
ORDER BY nutrition_grade