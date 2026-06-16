-- ============================================================
-- Migration: Add prev_meter and curr_meter to bills table
-- Also add address field if missing
-- Run this on your existing database
-- ============================================================

ALTER TABLE bills
ADD COLUMN prev_meter DECIMAL(10,2) DEFAULT 0.00 AFTER total_amount,
ADD COLUMN curr_meter DECIMAL(10,2) DEFAULT 0.00 AFTER prev_meter;

-- Update existing records with calculated values
UPDATE bills b
JOIN (
  SELECT b1.id,
    COALESCE(
      (SELECT b2.curr_meter
       FROM bills b2
       WHERE b2.house_id = b1.house_id
         AND (b2.period_year < b1.period_year OR (b2.period_year = b1.period_year AND b2.period_month < b1.period_month))
       ORDER BY b2.period_year DESC, b2.period_month DESC
       LIMIT 1),
      0
    ) AS calculated_prev
  FROM bills b1
) calc ON b.id = calc.id
SET b.prev_meter = calc.calculated_prev,
    b.curr_meter = calc.calculated_prev + b.usage_m3;
