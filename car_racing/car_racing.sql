CREATE TABLE Classes (
	class VARCHAR(100) NOT NULL,
	type VARCHAR(20) NOT NULL CHECK (type IN ('Racing', 'Street')), -- тип класса
	country VARCHAR(100) NOT NULL,
	numDoors INT NOT NULL,
	engineSize DECIMAL(3, 1) NOT NULL, -- размер двигателя в литрах
	weight INT NOT NULL,            	-- вес автомобиля в килограммах
	PRIMARY KEY (class)
);

CREATE TABLE Cars (
	name VARCHAR(100) NOT NULL,
	class VARCHAR(100) NOT NULL,
	year INT NOT NULL,
	PRIMARY KEY (name),
	FOREIGN KEY (class) REFERENCES Classes(class)
);

CREATE TABLE Races (
	name VARCHAR(100) NOT NULL,
	date DATE NOT NULL,
	PRIMARY KEY (name)
);

CREATE TABLE Results (
	car VARCHAR(100) NOT NULL,
	race VARCHAR(100) NOT NULL,
	position INT NOT NULL,
	PRIMARY KEY (car, race),
	FOREIGN KEY (car) REFERENCES Cars(name),
	FOREIGN KEY (race) REFERENCES Races(name)
);

INSERT INTO Classes (class, type, country, numDoors, engineSize, weight) VALUES
('SportsCar', 'Racing', 'USA', 2, 3.5, 1500),
('Sedan', 'Street', 'Germany', 4, 2.0, 1200),
('SUV', 'Street', 'Japan', 4, 2.5, 1800),
('Hatchback', 'Street', 'France', 5, 1.6, 1100),
('Convertible', 'Racing', 'Italy', 2, 3.0, 1300),
('Coupe', 'Street', 'USA', 2, 2.5, 1400),
('Luxury Sedan', 'Street', 'Germany', 4, 3.0, 1600),
('Pickup', 'Street', 'USA', 2, 2.8, 2000);

INSERT INTO Cars (name, class, year) VALUES
('Ford Mustang', 'SportsCar', 2020),
('BMW 3 Series', 'Sedan', 2019),
('Toyota RAV4', 'SUV', 2021),
('Renault Clio', 'Hatchback', 2020),
('Ferrari 488', 'Convertible', 2019),
('Chevrolet Camaro', 'Coupe', 2021),
('Mercedes-Benz S-Class', 'Luxury Sedan', 2022),
('Ford F-150', 'Pickup', 2021),
('Audi A4', 'Sedan', 2018),
('Nissan Rogue', 'SUV', 2020);

INSERT INTO Races (name, date) VALUES
('Indy 500', '2023-05-28'),
('Le Mans', '2023-06-10'),
('Monaco Grand Prix', '2023-05-28'),
('Daytona 500', '2023-02-19'),
('Spa 24 Hours', '2023-07-29'),
('Bathurst 1000', '2023-10-08'),
('Nürburgring 24 Hours', '2023-06-17'),
('Pikes Peak International Hill Climb', '2023-06-25');

INSERT INTO Results (car, race, position) VALUES
('Ford Mustang', 'Indy 500', 1),
('BMW 3 Series', 'Le Mans', 3),
('Toyota RAV4', 'Monaco Grand Prix', 2),
('Renault Clio', 'Daytona 500', 5),
('Ferrari 488', 'Le Mans', 1),
('Chevrolet Camaro', 'Monaco Grand Prix', 4),
('Mercedes-Benz S-Class', 'Spa 24 Hours', 2),
('Ford F-150', 'Bathurst 1000', 6),
('Audi A4', 'Nürburgring 24 Hours', 8),
('Nissan Rogue', 'Pikes Peak International Hill Climb', 3);

-- Задача 1

SELECT car_class,
       car_name,
       average_position,
       race_count
FROM (
    SELECT c.class AS car_class,
           r.car AS car_name,
           ROUND(AVG(r.position)::numeric, 4) AS average_position,
           COUNT(r.position) AS race_count,
           RANK() OVER (PARTITION BY c.class ORDER BY AVG(r.position)) AS rnk
    FROM Cars c
    JOIN Results r ON c.name = r.car
    GROUP BY c.class, r.car
) sub
WHERE rnk = 1
ORDER BY average_position;

-- Задача 2

SELECT c.name AS car_name,
       cl.class AS car_class,
       ROUND(AVG(r.position)::numeric, 4) AS average_position,
       COUNT(r.position) AS race_count,
       cl.country AS car_country
FROM Cars c
JOIN Classes cl ON c.class = cl.class
JOIN Results r ON c.name = r.car
GROUP BY c.name, cl.class, cl.country
ORDER BY AVG(r.position) ASC, c.name ASC
LIMIT 1;

-- Задача 3

WITH CarStats AS (
    SELECT c.name AS car_name,
           cl.class AS car_class,
           cl.country AS car_country,
           AVG(r.position)::numeric AS avg_position,
           COUNT(r.position) AS race_count
    FROM Cars c
    JOIN Classes cl ON c.class = cl.class
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, cl.class, cl.country
),
ClassStats AS (
    SELECT car_class,
           AVG(avg_position) AS class_avg_position,
           SUM(race_count) AS total_races
    FROM CarStats
    GROUP BY car_class
),
MinClass AS (
    SELECT car_class
    FROM ClassStats
    WHERE class_avg_position = (SELECT MIN(class_avg_position) FROM ClassStats)
)
SELECT cs.car_name,
       cs.car_class,
       ROUND(cs.avg_position::numeric, 4) AS average_position,
       cs.race_count,
       cs.car_country,
       cl.total_races
FROM CarStats cs
JOIN ClassStats cl ON cs.car_class = cl.car_class
JOIN MinClass mc ON cs.car_class = mc.car_class
ORDER BY average_position, car_name;

-- Задача 4

WITH CarStats AS (
    SELECT c.name AS car_name,
           cl.class AS car_class,
           cl.country AS car_country,
           AVG(r.position)::numeric AS average_position,
           COUNT(r.position) AS race_count
    FROM Cars c
    JOIN Classes cl ON c.class = cl.class
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, cl.class, cl.country
),
ClassStats AS (
    SELECT car_class,
           AVG(average_position) AS class_avg_position,
           COUNT(*) AS class_car_count
    FROM CarStats
    GROUP BY car_class
)
SELECT cs.car_name,
       cs.car_class,
       ROUND(cs.average_position::numeric, 4) AS average_position,
       cs.race_count,
       cs.car_country
FROM CarStats cs
JOIN ClassStats cl ON cs.car_class = cl.car_class
WHERE cs.average_position < cl.class_avg_position
  AND cl.class_car_count >= 2
ORDER BY cs.car_class, cs.average_position;

-- Задача 5

WITH CarStats AS (
    SELECT c.name AS car_name,
           cl.class AS car_class,
           cl.country AS car_country,
           AVG(r.position)::numeric AS average_position,
           COUNT(r.position) AS race_count
    FROM Cars c
    JOIN Classes cl ON c.class = cl.class
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, cl.class, cl.country
),
ClassStats AS (
    SELECT car_class,
           SUM(race_count) AS total_races,
           SUM(CASE WHEN average_position > 3.0 THEN 1 ELSE 0 END) AS low_position_count
    FROM CarStats
    GROUP BY car_class
)
SELECT cs.car_name,
       cs.car_class,
       ROUND(cs.average_position::numeric, 4) AS average_position,
       cs.race_count,
       cs.car_country,
       cl.total_races,
       cl.low_position_count
FROM CarStats cs
JOIN ClassStats cl ON cs.car_class = cl.car_class
WHERE cl.low_position_count > 0
ORDER BY cl.low_position_count DESC, cs.car_class, cs.car_name;