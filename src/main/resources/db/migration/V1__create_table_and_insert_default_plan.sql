-- create ENUM type FILE_UPLOAD_TYPE if not exists
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'file_upload_type') THEN
        CREATE TYPE FILE_UPLOAD_TYPE AS ENUM ('face', 'id_card');
    END IF;
END
$$;

-- create ENUM type STATUS_TYPE if not exists
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'status_type') THEN
        CREATE TYPE STATUS_TYPE AS ENUM ('created', 'processing', 'completed', 'failed');
    END IF;
END
$$;

-- create plan table
CREATE TABLE IF NOT EXISTS plan (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    base_cost NUMERIC(10,2) NOT NULL,
    per_call_cost NUMERIC(10,2) NOT NULL,
    upload_cost_per_mb NUMERIC(10,2) NOT NULL
);

-- create client table
CREATE TABLE IF NOT EXISTS client (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    email VARCHAR(50) NOT NULL,
    plan_id INTEGER NOT NULL REFERENCES plan(id),
    refresh_token VARCHAR(50),
    access_key VARCHAR(10),
    secret_key_hash VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- create upload table
CREATE TABLE IF NOT EXISTS upload (
    id SERIAL PRIMARY KEY,
    type FILE_UPLOAD_TYPE,
    client_id INTEGER NOT NULL REFERENCES client(id),
    file_path VARCHAR(100) NOT NULL,
    file_size_kb BIGINT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- create face_match table
CREATE TABLE IF NOT EXISTS face_match (
    id SERIAL PRIMARY KEY,
    client_id INTEGER REFERENCES client(id),
    upload_id1 INTEGER REFERENCES upload(id),
    upload_id2 INTEGER REFERENCES upload(id),
    match_score INTEGER,
    job_id VARCHAR(100),
    status STATUS_TYPE,
    completed_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    processed_at TIMESTAMP,
    failed_reason VARCHAR(100),
    failed_at TIMESTAMP
);

-- create ocr table
CREATE TABLE IF NOT EXISTS ocr (
    id SERIAL PRIMARY KEY,
    client_id INTEGER REFERENCES client(id),
    upload_id INTEGER REFERENCES upload(id),
    details JSONB,
    job_id VARCHAR(100),
    status STATUS_TYPE,
    completed_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    processed_at TIMESTAMP,
    failed_reason VARCHAR(100),
    failed_at TIMESTAMP
);

-- insert default plans (ignore duplicates)
INSERT INTO plan (name, base_cost, per_call_cost, upload_cost_per_mb)
VALUES
    ('basic', '10', '0.1', '0.1'),
    ('advanced', '15', '0.05', '0.05'),
    ('enterprise', '20', '0.1', '0.01')
ON CONFLICT (name) DO NOTHING;
