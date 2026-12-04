# Projetos

Repositório público focado em demonstrar projetos, protótipos e estruturas base de desenvolvimento web, APIs e modelagem de banco de dados.

## Projetos Disponíveis

## Projetos Disponíveis

| Pasta | Descrição | Principais Tecnologias |
| :--- | :--- | :--- |
| `Modelo base do Reddit` | Plataforma base de fórum estilo Reddit com feed ordenável, comunidades, sistema de votos, árvore de comentários aninhados, API REST e schema SQL completo. | HTML5, Tailwind CSS, JavaScript, Node.js, Express, PostgreSQL |
| `site-institucional-base` | Estrutura modular de site institucional responsivo com seções de Hero, Sobre (Missão, Visão e Valores), Serviços filtráveis, Cases, FAQ e formulário de contato com consentimento LGPD. | HTML5, Tailwind CSS, JavaScript |
| `neal-fun-base` | Portal de experimentos interativos estilo neal.fun com registro modular de mini-apps, filtros por categoria e três jogos/simuladores prontos (*Gaste R$ 100 Bilhões*, *Círculo Perfeito* e *Alquimia Infinita*). | HTML5, Tailwind CSS, JavaScript, Canvas API |
| `loja-erp-pdv-base` | Sistema base de ERP e Frente de Caixa (PDV) para loja estilo MarketUP com baixa automática de estoque, cálculo de troco, cupom não-fiscal, movimentações de caixa, clientes e schema SQL. | HTML5, Tailwind CSS, JavaScript, PostgreSQL |
| `css-lab-estilos` | Laboratório interativo de CSS com 6 abas de estilos (*Glassmorphism*, *Neobrutalism*, *Neumorphism*, *Minimalismo Editorial*, *Dark Tech / Neon* e *Grid Responsivo*), preview com slider ao vivo, guia de uso e código comentado para copiar. | HTML5, Tailwind CSS, CSS3, JavaScript |
| `arquitetura-site-base` | Estrutura editorial responsiva para escritório de arquitetura e urbanismo com portfólio filtrável por tipologia, modal de ficha técnica, etapas de processo e formulário de briefing. | HTML5, Tailwind CSS, JavaScript |

## Estrutura do Repositório

```text
Projetos/
├── Modelo base do Reddit/
│   ├── backend/          # API REST em Node.js + Express
│   ├── database/         # Schema SQL (schema.sql) e dados iniciais (seed.sql)
│   ├── frontend/         # Interface web interativa (index.html)
│   └── README.md
├── site-institucional-base/
│   ├── index.html        # Página institucional completa e responsiva
│   └── README.md
└── README.md
```

## Como Executar Localmente

Clone o repositório:

```bash
git clone https://github.com/Rick8011/Projetos.git
cd Projetos
```

### Para testar os frontends estáticos

Basta abrir o arquivo `index.html` de qualquer projeto diretamente no navegador ou usar uma extensão como o **Live Server**.

### Para rodar o backend do Modelo base do Reddit

1. Crie o banco no PostgreSQL e execute `database/schema.sql` e `database/seed.sql`.
2. Acesse a pasta `backend/`, copie `.env.example` para `.env` e preencha suas credenciais.
3. Instale as dependências e inicie o servidor:

```bash
npm install
npm start
```

## Autor

Desenvolvido por **Ricardo** ([@Rick8011](https://github.com/Rick8011)).
