DROP TABLE IF EXISTS price_log;
DROP TABLE IF EXISTS ticket;
DROP TABLE IF EXISTS booking;
DROP TABLE IF EXISTS payment;
DROP TABLE IF EXISTS flight;
DROP TABLE IF EXISTS customer;
DROP TABLE IF EXISTS seat;
DROP TABLE IF EXISTS aircraft;
DROP TABLE IF EXISTS airport;

CREATE TABLE airport (
    airport_id SERIAL PRIMARY KEY,
    airport_name VARCHAR(255) NOT NULL,
    iata_code CHAR(3) NOT NULL UNIQUE,
    city VARCHAR(255) NOT NULL,
    country VARCHAR(255) NOT NULL
);
CREATE TABLE aircraft (
    aircraft_id SERIAL PRIMARY KEY,
    model_name VARCHAR(255) NOT NULL,
    capacity INTEGER NOT NULL
);
CREATE TABLE seat (
    seat_id SERIAL PRIMARY KEY,
    aircraft_id INTEGER NOT NULL,
    seat_number VARCHAR(20) NOT NULL,
    seat_class VARCHAR(50) NOT NULL,
    FOREIGN KEY (aircraft_id) REFERENCES aircraft (aircraft_id)
);
CREATE TABLE customer (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(255) NOT NULL,
    last_name VARCHAR(255) NOT NULL,
    gender VARCHAR(50) NOT NULL,
    document_type VARCHAR(50) NOT NULL,
    document_number VARCHAR(255) NOT NULL UNIQUE
);
CREATE TABLE flight (
    flight_id SERIAL PRIMARY KEY,
    flight_number VARCHAR(20) NOT NULL,
    departure_airport_id INTEGER NOT NULL,
    departure_time TIMESTAMP NOT NULL,
    arrival_airport_id INTEGER NOT NULL,
    arrival_time TIMESTAMP NOT NULL,
    aircraft_id INTEGER NOT NULL,
    base_price FLOAT NOT NULL,
    FOREIGN KEY (arrival_airport_id) REFERENCES airport (airport_id),
    FOREIGN KEY (departure_airport_id) REFERENCES airport (airport_id),
    FOREIGN KEY (aircraft_id) REFERENCES aircraft (aircraft_id)
);
CREATE TABLE payment (
    payment_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    amount FLOAT NOT NULL,
    payment_status VARCHAR(50) NOT NULL,
    created_at TIMESTAMP NOT NULL,
    cleared_at TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
);
CREATE TABLE booking (
    booking_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    payment_id INTEGER,
    booking_date TIMESTAMP NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customer (customer_id),
    FOREIGN KEY (payment_id) REFERENCES payment (payment_id)
);
CREATE TABLE ticket (
    ticket_id SERIAL PRIMARY KEY,
    booking_id INTEGER NOT NULL,
    flight_id INTEGER NOT NULL,
    seat_id INTEGER NOT NULL,
    final_price FLOAT NOT NULL,
    FOREIGN KEY (flight_id) REFERENCES flight (flight_id),
    FOREIGN KEY (seat_id) REFERENCES seat (seat_id),
    FOREIGN KEY (booking_id) REFERENCES booking (booking_id)
);
CREATE TABLE price_log (
    price_log_id SERIAL PRIMARY KEY,
    flight_id INTEGER NOT NULL,
    old_price FLOAT NOT NULL,
    new_price FLOAT NOT NULL,
    changed_at TIMESTAMP NOT NULL,
    FOREIGN KEY (flight_id) REFERENCES flight (flight_id)
);
