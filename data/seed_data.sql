INSERT INTO airport (airport_name, iata_code, city, country) VALUES
('John F. Kennedy International Airport', 'JFK', 'New York', 'USA'),
('Warsaw Chopin Airport', 'WAW', 'Warsaw', 'Poland'),
('London Heathrow Airport', 'LHR', 'London', 'UK'),
('Tokyo Haneda Airport', 'HND', 'Tokyo', 'Japan'),
('Frankfurt Airport', 'FRA', 'Frankfurt', 'Germany'),
('Charles de Gaulle Airport', 'CDG', 'Paris', 'France'),
('Dubai International Airport', 'DXB', 'Dubai', 'UAE'),
('Singapore Changi Airport', 'SIN', 'Singapore', 'Singapore'),
('Los Angeles International Airport', 'LAX', 'Los Angeles', 'USA'),
('Adolfo Suárez Madrid–Barajas Airport', 'MAD', 'Madrid', 'Spain');

INSERT INTO aircraft (model_name, capacity) VALUES
('Embraer E195', 80),
('Airbus A220-300', 120),
('Boeing 737-800', 180),
('Airbus A320neo', 180),
('Boeing 737 MAX 9', 210),
('Airbus A330-900', 252),
('Boeing 787-9 Dreamliner', 294),
('Boeing 777-300ER', 360);

INSERT INTO customer (
    first_name, last_name, gender, document_type, document_number
)
SELECT
    (ARRAY[
        'John', 'Jane', 'Michael', 'Emily', 'Robert', 'David', 'Anna',
        'Chris', 'Maria', 'James', 'Oliver', 'Emma', 'William',
        'Sophia', 'Alexander'
    ])[floor(random() * 15) + 1] AS first_name,
    (ARRAY[
        'Smith', 'Doe', 'Johnson', 'Brown', 'Taylor', 'Miller', 'Wilson',
        'Davis', 'White', 'Clark', 'Jones', 'Garcia', 'Martinez',
        'Rodriguez', 'Lee'
    ])[floor(random() * 15) + 1] AS last_name,
    (ARRAY['Male', 'Female', 'Other'])[floor(random() * 2.1) + 1] AS gender,
    (ARRAY['Passport', 'ID Card'])[floor(random() * 2) + 1] AS document_type,
    (10000000 + s.num)::varchar(50) AS document_number
FROM generate_series(1, 300) AS s (num);

INSERT INTO seat (aircraft_id, seat_number, seat_class)
WITH RECURSIVE row_generator AS (
    SELECT 1 AS rn
    UNION ALL
    SELECT rn + 1 FROM row_generator
    WHERE rn < 42
),

letter_generator AS (
    SELECT unnest(ARRAY['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'J']) AS letter
)

SELECT
    a.aircraft_id,
    rg.rn::text || lg.letter AS seat_number,
    CASE WHEN rg.rn <= 4 THEN 'Business' ELSE 'Economy' END AS seat_class
FROM aircraft AS a
INNER JOIN row_generator AS rg
    ON rg.rn <= CASE
        WHEN a.model_name = 'Embraer E195' THEN 20
        WHEN a.model_name = 'Airbus A220-300' THEN 24
        WHEN a.model_name IN ('Boeing 737-800', 'Airbus A320neo') THEN 30
        WHEN a.model_name = 'Boeing 737 MAX 9' THEN 35
        WHEN
            a.model_name IN ('Airbus A330-900', 'Boeing 787-9 Dreamliner')
            THEN 42
        ELSE 40
    END
INNER JOIN letter_generator AS lg ON (
    (a.model_name = 'Embraer E195' AND lg.letter IN ('A', 'B', 'C', 'D'))
    OR (
        a.model_name = 'Airbus A220-300'
        AND lg.letter IN ('A', 'B', 'C', 'D', 'E')
    )
    OR (
        a.model_name IN ('Boeing 737-800', 'Airbus A320neo', 'Boeing 737 MAX 9')
        AND lg.letter IN ('A', 'B', 'C', 'D', 'E', 'F')
    )
    OR (
        a.model_name IN ('Airbus A330-900', 'Boeing 787-9 Dreamliner')
        AND lg.letter IN ('A', 'B', 'C', 'D', 'E', 'F', 'G')
    )
    OR (a.model_name = 'Boeing 777-300ER')
);

INSERT INTO flight (
    flight_number, departure_airport_id, departure_time,
    arrival_airport_id, arrival_time, aircraft_id, base_price
)
SELECT DISTINCT ON (s.num)
    'FL' || (100 + s.num)::text AS flight_number,
    a1.airport_id AS departure_airport_id,
    now() + (s.num * 12 || ' hours')::interval AS departure_time,
    a2.airport_id AS arrival_airport_id,
    now() + (s.num * 12 + 4 || ' hours')::interval AS arrival_time,
    ac.aircraft_id,
    (150 + floor(random() * 1200))::numeric(10, 2) AS base_price
FROM generate_series(1, 70) AS s (num)
INNER JOIN airport AS a1 ON TRUE
INNER JOIN airport AS a2 ON a1.airport_id <> a2.airport_id
INNER JOIN aircraft AS ac ON TRUE
ORDER BY s.num, random();

INSERT INTO payment (
    customer_id, amount, payment_status, created_at, cleared_at
)
SELECT DISTINCT ON (s.num)
    cu.customer_id,
    (150 + floor(random() * 1500))::numeric(10, 2) AS amount,
    (ARRAY['Completed', 'Pending', 'Failed'])[floor(random() * 3) + 1]
        AS payment_status,
    now() - (s.num * 3 || ' hours')::interval AS created_at,
    CASE
        WHEN random() > 0.25
            THEN
                now() - (s.num * 3 || ' hours')::interval + interval '4 minutes'
    END AS cleared_at
FROM generate_series(1, 150) AS s (num)
INNER JOIN customer AS cu ON TRUE
ORDER BY s.num, random();

INSERT INTO booking (customer_id, payment_id, booking_date)
SELECT
    p.customer_id,
    p.payment_id,
    p.created_at AS booking_date
FROM payment AS p
WHERE p.payment_status IN ('Completed', 'Pending');

INSERT INTO ticket (booking_id, flight_id, seat_id, final_price)
WITH selected_seats AS (
    SELECT DISTINCT ON (b.booking_id)
        b.booking_id,
        f.flight_id,
        f.base_price,
        st.seat_id,
        st.seat_class
    FROM booking AS b
    INNER JOIN flight AS f ON TRUE
    INNER JOIN seat AS st ON f.aircraft_id = st.aircraft_id
    ORDER BY b.booking_id, random()
)

SELECT
    ss.booking_id,
    ss.flight_id,
    ss.seat_id,
    ss.base_price
    * (CASE WHEN ss.seat_class = 'Business' THEN 1.6 ELSE 1.0 END)
        AS final_price
FROM selected_seats AS ss;
