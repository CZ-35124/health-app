-- Schema mốc 1: app kiểm soát chỉ số sức khỏe (PostgreSQL)

CREATE TABLE users (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email         VARCHAR(255) NOT NULL,
    password_hash VARCHAR(100) NOT NULL,
    role          VARCHAR(10)  NOT NULL DEFAULT 'USER'
                  CHECK (role IN ('USER', 'ADMIN')),
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- Email không phân biệt chữ hoa, chữ thường
CREATE UNIQUE INDEX uq_users_email ON users (lower(email));

CREATE TABLE profiles (
    user_id          BIGINT PRIMARY KEY REFERENCES users (id) ON DELETE CASCADE,
    birth_date       DATE        NOT NULL,
    sex              VARCHAR(6)  NOT NULL CHECK (sex IN ('MALE', 'FEMALE')),
    activity_level   VARCHAR(20) NOT NULL
                     CHECK (activity_level IN ('SEDENTARY', 'LIGHT', 'MODERATE', 'ACTIVE', 'VERY_ACTIVE')),
    condition_status VARCHAR(10) NOT NULL DEFAULT 'UNKNOWN'
                     CHECK (condition_status IN ('UNKNOWN', 'NONE', 'HAS')),
    conditions       TEXT,        -- mã bệnh, cách nhau bằng dấu phẩy
    consented_at     TIMESTAMPTZ NOT NULL,
    CHECK (condition_status = 'HAS' OR conditions IS NULL)
);

CREATE TABLE measurements (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id     BIGINT       NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    height_cm   NUMERIC(4,1) NOT NULL CHECK (height_cm BETWEEN 100 AND 250),
    weight_kg   NUMERIC(4,1) NOT NULL CHECK (weight_kg BETWEEN 25 AND 300),
    waist_cm    NUMERIC(4,1) CHECK (waist_cm BETWEEN 40 AND 200),
    hip_cm      NUMERIC(4,1) CHECK (hip_cm BETWEEN 50 AND 200),
    measured_at TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_measurements_user_time ON measurements (user_id, measured_at DESC);

CREATE TABLE assessments (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    measurement_id BIGINT       NOT NULL UNIQUE REFERENCES measurements (id) ON DELETE CASCADE,
    bmi            NUMERIC(5,2) NOT NULL,
    bmr            NUMERIC(6,1) NOT NULL,
    tdee           NUMERIC(6,1) NOT NULL,
    whtr           NUMERIC(4,3),           -- trống nếu không nhập vòng eo
    activity_level VARCHAR(20)  NOT NULL,
    rule_version   INTEGER      NOT NULL
);

CREATE TABLE recommendation_rules (
    id                 BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    metric             VARCHAR(10)  NOT NULL CHECK (metric IN ('BMI', 'WHTR')),
    min_value          NUMERIC(6,3),       -- tính cả giá trị này; trống = không giới hạn
    max_value          NUMERIC(6,3),       -- không tính giá trị này; trống = không giới hạn
    excluded_condition VARCHAR(50),
    content            TEXT         NOT NULL,
    source             VARCHAR(500) NOT NULL,
    version            INTEGER      NOT NULL DEFAULT 1,
    active             BOOLEAN      NOT NULL DEFAULT TRUE,
    CHECK (min_value IS NULL OR max_value IS NULL OR min_value < max_value)
);

CREATE TABLE recommendations (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    assessment_id BIGINT NOT NULL REFERENCES assessments (id) ON DELETE CASCADE,
    rule_id       BIGINT NOT NULL REFERENCES recommendation_rules (id),
    content       TEXT   NOT NULL          -- bản sao nội dung tại thời điểm đánh giá
);

CREATE INDEX idx_recommendations_assessment ON recommendations (assessment_id);
