-- TRIGGER FUNCTIONS
-- Function logs the history of flight base price changes into price_log table.
CREATE OR REPLACE FUNCTION log_price_change()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO price_log (
        flight_id,
        old_price,
        new_price,
        changed_at
    )
    VALUES (
        OLD.flight_id,
        OLD.base_price,
        NEW.base_price,
        CURRENT_TIMESTAMP
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- BUSINESS FUNCTIONS
CREATE OR REPLACE FUNCTION search_flights(
    departure_iata CHAR(3),
    arrival_iata CHAR(3),
    prefered_date DATE
)
RETURNS TABLE (
    out_flight_number VARCHAR(20),
    out_departure_airport VARCHAR(255),
    out_arrival_airport VARCHAR(255),
    out_departure_date DATE,
    out_base_price FLOAT
) AS $$
BEGIN
    RETURN QUERY SELECT 
    flight_number,
    dep.airport_name AS departure_airport,
    arr.airport_name AS arrival_airport,
    departure_time::date AS departure_date,
    base_price
    FROM flight AS f
    JOIN airport AS dep ON f.departure_airport_id = dep.airport_id
    JOIN airport AS arr ON f.arrival_airport_id = arr.airport_id
    WHERE (
        dep.iata_code = departure_iata
        AND arr.iata_code = arrival_iata
        AND f.departure_time::date = prefered_date);
END
$$ LANGUAGE plpgsql;
