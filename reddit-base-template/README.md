# Modelo Base — Site Estilo Reddit

Estrutura completa de projeto para uma plataforma de posts, comunidades e comentários aninhados estilo Reddit.

## Estrutura de Pastas

```
reddit-base-template/
├── database/
│   ├── schema.sql          # Tabelas (users, communities, posts, comments, votes, saved_posts), índices e view hot_rank
│   └── seed.sql            # Dados iniciais de exemplo
├── backend/
│   ├── package.json        # Dependências Express, pg, bcryptjs, jsonwebtoken
│   ├── .env.example        # Configuração de banco e JWT
│   └── server.js           # API REST completa (auth, comunidades, feed, árvore de comentários, votos)
└── frontend/
    └── index.html          # Protótipo SPA completo (Feed, Post/Comentários, Comunidade, Criar Post, Perfil, Login)
```

## Estrutura das Páginas (Frontend)

1. **Feed Principal (`#/`)**: Ordenação (*Em alta*, *Recentes*, *Mais votados*), busca global, cards com upvote/downvote, flair e bookmark.
2. **Página do Post (`#/post/:id`)**: Conteúdo completo + árvore recursiva de comentários com linhas guia clicáveis para colapsar/expandir threads e resposta em qualquer nível.
3. **Página da Comunidade (`#/c/:slug`)**: Banner, descrição, contador de membros, botão Entrar/Sair e regras na barra lateral.
4. **Criar Post (`#/submit`)**: Seleção de comunidade, tipo (`Texto`, `Link`, `Imagem`), flair e corpo do post.
5. **Perfil do Usuário (`#/u/:username`)**: Karma, abas de Posts, Comentários e Salvos.
6. **Modal de Autenticação**: Login e cadastro integrados.

## Como Rodar Localmente

1. Crie o banco PostgreSQL e execute os scripts:
   ```bash
   createdb reddit_base
   psql -d reddit_base -f database/schema.sql
   psql -d reddit_base -f database/seed.sql
   ```
2. Configure e inicie o backend:
   ```bash
   cd backend
   cp .env.example .env
   npm install
   npm start
   ```
3. Abra `frontend/index.html` no navegador (ou sirva via `npx serve frontend`).
