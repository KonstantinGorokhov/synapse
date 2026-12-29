CREATE TABLE collections
(
    id              UUID PRIMARY KEY      DEFAULT gen_random_uuid(),
    name            VARCHAR(255) NOT NULL UNIQUE,
    description     TEXT,
    qdrant_name     VARCHAR(255) NOT NULL UNIQUE,
    embedding_model VARCHAR(255) NOT NULL,
    vector_size     INTEGER      NOT NULL,
    distance        VARCHAR(20)  NOT NULL,
    status          VARCHAR(20)  NOT NULL DEFAULT 'pending',
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    CONSTRAINT collections_vector_size_check
        CHECK (vector_size > 0),

    CONSTRAINT collections_distance_check
        CHECK (distance IN ('Cosine', 'Dot', 'Euclid', 'Manhattan')),

    CONSTRAINT collections_status_check
        CHECK (status IN ('pending', 'active', 'failed'))
);