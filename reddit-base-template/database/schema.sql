-- ============================================================================
-- Schema SQL — Modelo Base Estilo Reddit (PostgreSQL 14+)
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Usuários
CREATE TABLE users (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username        VARCHAR(32) NOT NULL UNIQUE,
    email           VARCHAR(255) NOT NULL UNIQUE,
    password_hash   TEXT NOT NULL,
    bio             TEXT DEFAULT '',
    avatar_url      TEXT DEFAULT '',
    karma           INTEGER NOT NULL DEFAULT 0,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Comunidades (equivalente aos Subreddits)
CREATE TABLE communities (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    slug            VARCHAR(40) NOT NULL UNIQUE, -- ex: 'tecnologia' -> c/tecnologia
    name            VARCHAR(80) NOT NULL,
    description     TEXT NOT NULL DEFAULT '',
    rules           JSONB NOT NULL DEFAULT '[]'::jsonb,
    member_count    INTEGER NOT NULL DEFAULT 0,
    created_by      UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Membros das Comunidades
CREATE TABLE community_members (
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    community_id    UUID NOT NULL REFERENCES communities(id) ON DELETE CASCADE,
    role            VARCHAR(20) NOT NULL DEFAULT 'member' CHECK (role IN ('member', 'moderator', 'admin')),
    joined_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, community_id)
);

-- 4. Posts
CREATE TABLE posts (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    community_id    UUID NOT NULL REFERENCES communities(id) ON DELETE CASCADE,
    author_id       UUID REFERENCES users(id) ON DELETE SET NULL,
    title           VARCHAR(300) NOT NULL,
    content         TEXT DEFAULT '',
    post_type       VARCHAR(16) NOT NULL DEFAULT 'text' CHECK (post_type IN ('text', 'link', 'image')),
    media_url       TEXT DEFAULT '',
    flair           VARCHAR(40) DEFAULT '',
    score           INTEGER NOT NULL DEFAULT 1,
    comment_count   INTEGER NOT NULL DEFAULT 0,
    is_pinned       BOOLEAN NOT NULL DEFAULT FALSE,
    is_deleted      BOOLEAN NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Comentários Aninhados (Árvore via parent_id)
CREATE TABLE comments (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    post_id         UUID NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    author_id       UUID REFERENCES users(id) ON DELETE SET NULL,
    parent_id       UUID REFERENCES comments(id) ON DELETE CASCADE, -- NULL = comentário raiz
    content         TEXT NOT NULL,
    score           INTEGER NOT NULL DEFAULT 1,
    depth           SMALLINT NOT NULL DEFAULT 0,
    is_deleted      BOOLEAN NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Votos (Polimórfico para Posts e Comentários)
CREATE TABLE votes (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    target_type     VARCHAR(10) NOT NULL CHECK (target_type IN ('post', 'comment')),
    target_id       UUID NOT NULL,
    value           SMALLINT NOT NULL CHECK (value IN (-1, 1)),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, target_type, target_id)
);

-- 7. Posts Salvos (Bookmarks)
CREATE TABLE saved_posts (
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    post_id         UUID NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    saved_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, post_id)
);

-- ============================================================================
-- Índices para Performance de Feed e Árvore de Comentários
-- ============================================================================
CREATE INDEX idx_posts_community_created ON posts (community_id, created_at DESC) WHERE is_deleted = FALSE;
CREATE INDEX idx_posts_score ON posts (score DESC, created_at DESC) WHERE is_deleted = FALSE;
CREATE INDEX idx_posts_author ON posts (author_id, created_at DESC);
CREATE INDEX idx_comments_post_parent ON comments (post_id, parent_id, created_at ASC);
CREATE INDEX idx_votes_target ON votes (target_type, target_id);

-- ============================================================================
-- View: Ranking "Em Alta" (Hot Score simplificado estilo Reddit)
-- ============================================================================
CREATE OR REPLACE VIEW v_posts_hot AS
SELECT
    p.*,
    c.slug AS community_slug,
    c.name AS community_name,
    u.username AS author_username,
    (
        SIGN(p.score) * LOG(GREATEST(ABS(p.score), 1))
        + EXTRACT(EPOCH FROM (p.created_at - TIMESTAMPTZ '2025-01-01 00:00:00Z')) / 45000.0
    ) AS hot_rank
FROM posts p
JOIN communities c ON c.id = p.community_id
LEFT JOIN users u ON u.id = p.author_id
WHERE p.is_deleted = FALSE;
