
-- Database project

-- 0) Make and use a schema
CREATE DATABASE IF NOT EXISTS jdm_intro
  CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE jdm_intro;

-- 1) Drop old tables so re-runs are safe
DROP TABLE IF EXISTS CarModInstall;
DROP TABLE IF EXISTS Meets;
DROP TABLE IF EXISTS Cars;
DROP TABLE IF EXISTS ModCatalog;
DROP TABLE IF EXISTS Users;

-- 2) Create tables (5 total)

CREATE TABLE Users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  name    VARCHAR(80)  NOT NULL,
  email   VARCHAR(120) NOT NULL UNIQUE,
  role    VARCHAR(20)  NOT NULL  -- 'owner' or 'organizer'
) ENGINE=InnoDB;

CREATE TABLE ModCatalog (
  mod_id      INT AUTO_INCREMENT PRIMARY KEY,
  part_name   VARCHAR(80) NOT NULL,
  brand       VARCHAR(60),
  mod_type    VARCHAR(40),
  part_number VARCHAR(60)
) ENGINE=InnoDB;

CREATE TABLE Cars (
  car_id       INT AUTO_INCREMENT PRIMARY KEY,
  owner_id     INT NOT NULL,
  make         VARCHAR(40) NOT NULL,
  model        VARCHAR(40) NOT NULL,
  year         SMALLINT    NOT NULL,
  engine_code  VARCHAR(40),
  transmission VARCHAR(20),
  color        VARCHAR(20),
  mileage      INT,
  CONSTRAINT fk_cars_owner FOREIGN KEY (owner_id)
    REFERENCES Users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Meets (
  meet_id       INT AUTO_INCREMENT PRIMARY KEY,
  organizer_id  INT NOT NULL,
  meet_date     DATE NOT NULL,
  theme         VARCHAR(60),
  location_text VARCHAR(120),
  CONSTRAINT fk_meets_organizer FOREIGN KEY (organizer_id)
    REFERENCES Users(user_id)
) ENGINE=InnoDB;

CREATE TABLE CarModInstall (
  install_id   INT AUTO_INCREMENT PRIMARY KEY,
  car_id       INT NOT NULL,
  mod_id       INT NOT NULL,
  install_date DATE,
  installed_by VARCHAR(80),
  cost         DECIMAL(10,2),
  CONSTRAINT fk_install_car FOREIGN KEY (car_id)
    REFERENCES Cars(car_id) ON DELETE CASCADE,
  CONSTRAINT fk_install_mod FOREIGN KEY (mod_id)
    REFERENCES ModCatalog(mod_id),
  CONSTRAINT uq_install UNIQUE (car_id, mod_id, install_date)
) ENGINE=InnoDB;

-- 3) Tiny sample data 

-- Users (2 owners + 1 organizer)
INSERT INTO Users (name,email,role) VALUES
('Kenji Sato','kenji@example.com','owner'),
('Alex Tran','alex.tran@example.com','owner'),
('Naomi Lee','naomi@example.com','organizer');

-- ModCatalog (3 parts)
INSERT INTO ModCatalog (part_name,brand,mod_type,part_number) VALUES
('HKS Coilovers','HKS','suspension','HKS-1234'),
('Tomei Exhaust','Tomei','exhaust','TOM-5678'),
('Brembo Big Brake Kit','Brembo','brakes','BRE-2468');

-- Cars (each tied to a user)
INSERT INTO Cars (owner_id,make,model,year,engine_code,transmission,color,mileage) VALUES
(1,'Nissan','Silvia S13',1993,'SR20DET','Manual','White',142000),
(2,'Toyota','Supra MK4',1998,'2JZ-GTE','Manual','Black',98000);

-- Meets (organized by Naomi)
INSERT INTO Meets (organizer_id,meet_date,theme,location_text) VALUES
(3,'2025-10-05','Cars & Coffee','300 Broadway, Bellevue'),
(3,'2025-11-12','Track Prep Night','4500 Oak St, Tacoma');

-- CarModInstall (link cars to parts)
INSERT INTO CarModInstall (car_id,mod_id,install_date,installed_by,cost) VALUES
(1,1,'2024-05-10','StreetWorks Garage',1299.99),
(2,2,'2024-07-21','Touge Performance',899.00);

-- 4) Views (2 total)

-- A. Car builds with part details
CREATE OR REPLACE VIEW v_car_mods AS
SELECT c.car_id, c.make, c.model, c.year,
       m.brand, m.part_name, m.mod_type,
       i.install_date, i.installed_by, i.cost
FROM CarModInstall i
JOIN Cars c       ON c.car_id = i.car_id
JOIN ModCatalog m ON m.mod_id = i.mod_id;

-- B. Meets with organizer names
CREATE OR REPLACE VIEW v_meets_with_organizers AS
SELECT me.meet_id, me.meet_date, me.theme, me.location_text,
       u.name AS organizer_name
FROM Meets me
JOIN Users u ON u.user_id = me.organizer_id;

-- 5) Simple queries to test

-- Q1: Cars and their owners
-- SELECT u.name AS owner, c.make, c.model, c.year
-- FROM Cars c JOIN Users u ON u.user_id = c.owner_id;

-- Q2: Build list (car + installed parts)
-- SELECT * FROM v_car_mods ORDER BY car_id, install_date;

-- Q3: Upcoming meets and organizer
-- SELECT * FROM v_meets_with_organizers ORDER BY meet_date;

-- Q4: Total mod spend per car
-- SELECT c.car_id, c.make, c.model, SUM(i.cost) AS total_spent
-- FROM Cars c LEFT JOIN CarModInstall i ON i.car_id = c.car_id
-- GROUP BY c.car_id, c.make, c.model;
