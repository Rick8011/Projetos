-- ============================================================================
-- Schema SQL — ERP & PDV para Loja (Estilo MarketUP) — PostgreSQL 14+
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Operadores / Usuários do Sistema
CREATE TABLE users (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name            VARCHAR(120) NOT NULL,
    email           VARCHAR(255) NOT NULL UNIQUE,
    password_hash   TEXT NOT NULL,
    role            VARCHAR(20) NOT NULL DEFAULT 'caixa' CHECK (role IN ('admin', 'gerente', 'caixa')),
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Clientes
CREATE TABLE customers (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name            VARCHAR(150) NOT NULL,
    document        VARCHAR(20) DEFAULT '', -- CPF ou CNPJ
    phone           VARCHAR(30) DEFAULT '',
    email           VARCHAR(255) DEFAULT '',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Produtos & Estoque
CREATE TABLE products (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sku             VARCHAR(40) NOT NULL UNIQUE,
    barcode         VARCHAR(64) DEFAULT '',
    name            VARCHAR(180) NOT NULL,
    category        VARCHAR(80) NOT NULL DEFAULT 'Geral',
    cost_price      NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    sale_price      NUMERIC(12, 2) NOT NULL CHECK (sale_price >= 0),
    stock_qty       INTEGER NOT NULL DEFAULT 0,
    min_stock       INTEGER NOT NULL DEFAULT 5,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Movimentações de Estoque (Auditoria de Entrada / Saída / Ajuste)
CREATE TABLE stock_movements (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    product_id      UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    user_id         UUID REFERENCES users(id) ON DELETE SET NULL,
    movement_type   VARCHAR(20) NOT NULL CHECK (movement_type IN ('entrada', 'saida', 'ajuste')),
    quantity        INTEGER NOT NULL,
    reason          VARCHAR(200) DEFAULT '',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Caixas (Abertura e Fechamento)
CREATE TABLE cash_registers (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    operator_id     UUID REFERENCES users(id) ON DELETE SET NULL,
    opened_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    closed_at       TIMESTAMPTZ,
    opening_balance NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    closing_balance NUMERIC(12, 2),
    status          VARCHAR(15) NOT NULL DEFAULT 'aberto' CHECK (status IN ('aberto', 'fechado'))
);

-- 6. Vendas (PDV)
CREATE TABLE sales (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sale_number     SERIAL,
    register_id     UUID REFERENCES cash_registers(id) ON DELETE SET NULL,
    operator_id     UUID REFERENCES users(id) ON DELETE SET NULL,
    customer_id     UUID REFERENCES customers(id) ON DELETE SET NULL,
    subtotal        NUMERIC(12, 2) NOT NULL,
    discount        NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    total           NUMERIC(12, 2) NOT NULL,
    payment_method  VARCHAR(30) NOT NULL CHECK (payment_method IN ('dinheiro', 'pix', 'credito', 'debito')),
    amount_paid     NUMERIC(12, 2) NOT NULL,
    change_amount   NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    status          VARCHAR(20) NOT NULL DEFAULT 'concluida' CHECK (status IN ('concluida', 'cancelada')),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. Itens da Venda
CREATE TABLE sale_items (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sale_id         UUID NOT NULL REFERENCES sales(id) ON DELETE CASCADE,
    product_id      UUID NOT NULL REFERENCES products(id),
    quantity        INTEGER NOT NULL CHECK (quantity > 0),
    unit_price      NUMERIC(12, 2) NOT NULL,
    total_price     NUMERIC(12, 2) NOT NULL
);

-- 8. Movimentações Financeiras do Caixa (Vendas, Suprimentos e Sangrias)
CREATE TABLE cash_movements (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    register_id     UUID NOT NULL REFERENCES cash_registers(id) ON DELETE CASCADE,
    sale_id         UUID REFERENCES sales(id) ON DELETE SET NULL,
    movement_type   VARCHAR(20) NOT NULL CHECK (movement_type IN ('venda', 'suprimento', 'sangria')),
    amount          NUMERIC(12, 2) NOT NULL,
    description     VARCHAR(255) DEFAULT '',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Índices para Busca Rápida no PDV e Relatórios
CREATE INDEX idx_products_sku ON products (sku);
CREATE INDEX idx_products_barcode ON products (barcode);
CREATE INDEX idx_sales_created_at ON sales (created_at DESC);
CREATE INDEX idx_stock_movements_product ON stock_movements (product_id, created_at DESC);
