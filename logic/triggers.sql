-- Function body is located in logic/functions.sql.
CREATE TRIGGER trg_log_price_change
AFTER UPDATE ON flight
FOR EACH ROW
WHEN (old.base_price IS DISTINCT FROM new.base_price)
EXECUTE FUNCTION log_price_change();
