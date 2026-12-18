
CREATE DATABASE IF NOT EXISTS rutas_gastronomicas
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE rutas_gastronomicas;

CREATE TABLE COUNTRY (
    country_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    iso_code CHAR(2) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE REGION (
    region_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    country_id BIGINT NOT NULL,
    name VARCHAR(100) NOT NULL,
    UNIQUE (country_id, name),
    FOREIGN KEY (country_id) REFERENCES COUNTRY(country_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE CITY (
    city_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    region_id BIGINT NOT NULL,
    name VARCHAR(100) NOT NULL,
    latitude DECIMAL(10,7),
    longitude DECIMAL(10,7),
    UNIQUE (region_id, name),
    FOREIGN KEY (region_id) REFERENCES REGION(region_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE AREA (
    area_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    city_id BIGINT NOT NULL,
    name VARCHAR(100) NOT NULL,
    latitude DECIMAL(10,7),
    longitude DECIMAL(10,7),
    UNIQUE (city_id, name),
    UNIQUE (area_id, city_id),
    FOREIGN KEY (city_id) REFERENCES CITY(city_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE ROLE (
    role_id SMALLINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

INSERT INTO ROLE (name) VALUES
('GUIRI'),
('GUIA_LOCAL');

CREATE TABLE `USER` (
    user_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    role_id SMALLINT NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    display_name VARCHAR(100) NOT NULL,
    avatar_url VARCHAR(500),
    bio TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (role_id) REFERENCES ROLE(role_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE USER_LOCATION_PREFERENCE (
    user_id BIGINT PRIMARY KEY,
    country_id BIGINT,
    region_id BIGINT,
    city_id BIGINT,
    area_id BIGINT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES `USER`(user_id) ON DELETE CASCADE,
    FOREIGN KEY (country_id) REFERENCES COUNTRY(country_id),
    FOREIGN KEY (region_id) REFERENCES REGION(region_id),
    FOREIGN KEY (city_id) REFERENCES CITY(city_id),
    FOREIGN KEY (area_id) REFERENCES AREA(area_id),
    CHECK (
        (country_id IS NOT NULL) +
        (region_id IS NOT NULL) +
        (city_id IS NOT NULL) +
        (area_id IS NOT NULL) = 1
    )
) ENGINE=InnoDB;

CREATE TABLE CATEGORY (
    category_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    slug VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE ROUTE (
    route_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    creator_id BIGINT NOT NULL,
    category_id BIGINT NOT NULL,
    city_id BIGINT NOT NULL,
    area_id BIGINT,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    cover_image_url VARCHAR(500),
    estimated_duration_min INT,
    estimated_price DECIMAL(10,2),
    visibility ENUM('PUBLIC', 'PRIVATE') DEFAULT 'PUBLIC',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (creator_id) REFERENCES `USER`(user_id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES CATEGORY(category_id),
    FOREIGN KEY (city_id) REFERENCES CITY(city_id),
    FOREIGN KEY (area_id, city_id) REFERENCES AREA(area_id, city_id),
    CHECK (estimated_duration_min IS NULL OR estimated_duration_min >= 0),
    CHECK (estimated_price IS NULL OR estimated_price >= 0)
) ENGINE=InnoDB;

CREATE TABLE ESTABLISHMENT (
    establishment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    city_id BIGINT NOT NULL,
    area_id BIGINT,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    address VARCHAR(255),
    latitude DECIMAL(10,7),
    longitude DECIMAL(10,7),
    phone VARCHAR(30),
    website_url VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (establishment_id, city_id),
    FOREIGN KEY (city_id) REFERENCES CITY(city_id),
    FOREIGN KEY (area_id, city_id) REFERENCES AREA(area_id, city_id)
) ENGINE=InnoDB;

CREATE TABLE ROUTE_STOP (
    route_stop_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    route_id BIGINT NOT NULL,
    establishment_id BIGINT NOT NULL,
    stop_order INT NOT NULL,
    description TEXT,
    additional_info TEXT,
    recommended_dish VARCHAR(150),
    estimated_price DECIMAL(10,2),
    estimated_time_min INT,
    UNIQUE (route_id, stop_order),
    FOREIGN KEY (route_id) REFERENCES ROUTE(route_id) ON DELETE CASCADE,
    FOREIGN KEY (establishment_id) REFERENCES ESTABLISHMENT(establishment_id) ON DELETE RESTRICT,
    CHECK (stop_order > 0),
    CHECK (estimated_price IS NULL OR estimated_price >= 0),
    CHECK (estimated_time_min IS NULL OR estimated_time_min >= 0)
) ENGINE=InnoDB;

CREATE TABLE ROUTE_LIKE (
    user_id BIGINT NOT NULL,
    route_id BIGINT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, route_id),
    FOREIGN KEY (user_id) REFERENCES `USER`(user_id) ON DELETE CASCADE,
    FOREIGN KEY (route_id) REFERENCES ROUTE(route_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE ROUTE_FAVORITE (
    user_id BIGINT NOT NULL,
    route_id BIGINT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, route_id),
    FOREIGN KEY (user_id) REFERENCES `USER`(user_id) ON DELETE CASCADE,
    FOREIGN KEY (route_id) REFERENCES ROUTE(route_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE ROUTE_REVIEW (
    review_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    route_id BIGINT NOT NULL,
    rating SMALLINT NOT NULL,
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (user_id, route_id),
    FOREIGN KEY (user_id) REFERENCES `USER`(user_id) ON DELETE CASCADE,
    FOREIGN KEY (route_id) REFERENCES ROUTE(route_id) ON DELETE CASCADE,
    CHECK (rating BETWEEN 1 AND 5)
) ENGINE=InnoDB;

CREATE TABLE ROUTE_VIEW (
    view_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    route_id BIGINT NOT NULL,
    user_id BIGINT,
    viewed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (route_id) REFERENCES ROUTE(route_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES `USER`(user_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE FOLLOW (
    follower_id BIGINT NOT NULL,
    followed_id BIGINT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (follower_id, followed_id),
    FOREIGN KEY (follower_id) REFERENCES `USER`(user_id) ON DELETE CASCADE,
    FOREIGN KEY (followed_id) REFERENCES `USER`(user_id) ON DELETE CASCADE,
    CHECK (follower_id <> followed_id)
) ENGINE=InnoDB;

CREATE INDEX idx_route_city ON ROUTE(city_id);
CREATE INDEX idx_route_area ON ROUTE(area_id);
CREATE INDEX idx_route_creator ON ROUTE(creator_id);
CREATE INDEX idx_route_category ON ROUTE(category_id);
CREATE INDEX idx_route_visibility_created ON ROUTE(visibility, created_at);
CREATE INDEX idx_establishment_city ON ESTABLISHMENT(city_id);
CREATE INDEX idx_route_stop_establishment ON ROUTE_STOP(establishment_id);
CREATE INDEX idx_route_view_route_date ON ROUTE_VIEW(route_id, viewed_at);
CREATE INDEX idx_follow_followed ON FOLLOW(followed_id);
