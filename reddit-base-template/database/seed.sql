-- ============================================================================
-- Dados Iniciais (Seed) — Modelo Base Estilo Reddit
-- ============================================================================

INSERT INTO users (id, username, email, password_hash, bio, karma) VALUES
('11111111-1111-1111-1111-111111111111', 'ana_dev', 'ana@exemplo.com', '$2a$10$hashExemplo1', 'Engenheira de software e entusiasta de PostgreSQL.', 1420),
('22222222-2222-2222-2222-222222222222', 'lucas_ui', 'lucas@exemplo.com', '$2a$10$hashExemplo2', 'Designer de produto e interfaces web.', 890),
('33333333-3333-3333-3333-333333333333', 'marina_br', 'marina@exemplo.com', '$2a$10$hashExemplo3', 'Curiosa por tecnologia, café e open source.', 530);

INSERT INTO communities (id, slug, name, description, rules, member_count, created_by) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'programacao', 'Programação', 'Discussões sobre código, arquitetura, bancos de dados e carreira dev.', '["Seja respeitoso nos code reviews", "Inclua contexto e código reproduzível", "Sem spam ou autopromoção excessiva"]'::jsonb, 12450, '11111111-1111-1111-1111-111111111111'),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'design', 'Design & UI/UX', 'Interfaces, tipografia, sistemas de design e usabilidade.', '["Dê feedback construtivo", "Cite créditos ao compartilhar referências"]'::jsonb, 6820, '22222222-2222-2222-2222-222222222222'),
('cccccccc-cccc-cccc-cccc-cccccccccccc', 'tecnologia', 'Tecnologia', 'Notícias, hardware, IA e tendências do setor.', '["Use fontes confiáveis", "Títulos objetivos sem clickbait"]'::jsonb, 28900, '33333333-3333-3333-3333-333333333333');

INSERT INTO posts (id, community_id, author_id, title, content, post_type, flair, score, comment_count) VALUES
('d1111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '11111111-1111-1111-1111-111111111111', 'Por que usar adjacency list (parent_id) + CTE recursiva para comentários estilo Reddit?', 'Para a maioria das aplicações, uma tabela `comments` com `parent_id` autorreferenciado e índice em `(post_id, parent_id)` já resolve milhares de comentários com latência mínima.', 'text', 'Banco de Dados', 142, 3),
('d2222222-2222-2222-2222-222222222222', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '22222222-2222-2222-2222-222222222222', 'Dica de UI: linhas guia clicáveis para colapsar threads de comentários longas', 'Em fóruns com respostas aninhadas, tornar a linha vertical clicável melhora muito a leitura no celular e no desktop.', 'text', 'UX', 87, 1);

INSERT INTO comments (id, post_id, author_id, parent_id, content, score, depth) VALUES
('e1111111-1111-1111-1111-111111111111', 'd1111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222222', NULL, 'Concordo! E no frontend dá para montar a árvore em O(n) usando um Map por id.', 24, 0),
('e2222222-2222-2222-2222-222222222222', 'd1111111-1111-1111-1111-111111111111', '11111111-1111-1111-1111-111111111111', 'e1111111-1111-1111-1111-111111111111', 'Exatamente, evita queries extras e mantém a ordenação por score ou data.', 11, 1),
('e3333333-3333-3333-3333-333333333333', 'd1111111-1111-1111-1111-111111111111', '33333333-3333-3333-3333-333333333333', NULL, 'E se a thread passar de 10 níveis, vale limitar a indentação visual no CSS.', 9, 0),
('e4444444-4444-4444-4444-444444444444', 'd2222222-2222-2222-2222-222222222222', '33333333-3333-3333-3333-333333333333', NULL, 'Uso direto isso quando leio discussões longas!', 15, 0);
