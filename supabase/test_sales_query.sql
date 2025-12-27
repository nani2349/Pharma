-- Test query to verify the sales data structure
-- This matches the new query structure in the forecasting page

SELECT 
    s.id,
    s.created_at,
    json_agg(
        json_build_object(
            'quantity', si.quantity,
            'medicine_id', b.medicine_id
        )
    ) as sale_items
FROM sales s
INNER JOIN sale_items si ON si.sale_id = s.id
INNER JOIN batches b ON b.id = si.batch_id
WHERE s.created_at >= NOW() - INTERVAL '90 days'
GROUP BY s.id, s.created_at
LIMIT 5;
