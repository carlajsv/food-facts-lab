WITH source AS (

    SELECT *
    FROM raw_openfoodfacts

),

renamed AS (

    SELECT
        code AS barcode,
        product.product_name AS product_name,
        product.brands AS brands,
        product.countries AS countries,
        product.categories AS categories,
        product.nutrition_grades AS nutrition_grade,
        product.quantity AS quantity,
        product.image_url AS image_url,
        status,
        status_verbose

    FROM source
    WHERE status = 1

)

SELECT *
FROM renamed