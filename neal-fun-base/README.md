# LabBase.fun — Modelo Base Estilo Neal.fun

Estrutura modular de portal de experimentos interativos, micro-jogos e simuladores na web.

## Como Funciona

Cada experimento é registrado no array `EXPERIMENTS` com:
- `id`: identificador único
- `title` e `tagline`: nome e descrição curta exibidos no card
- `category`: categoria usada nos filtros da galeria (`simuladores`, `jogos`, `criativos`)
- `bg` e `icon`: cor de destaque e ícone Lucide
- `render(container)`: função que monta o mini-app na tela

## Experimentos Inclusos na Base

1. **Gaste R$ 100 Bilhões** (simulador financeiro com saldo e barra de progresso)
2. **Círculo Perfeito** (desenho livre em `<canvas>` com cálculo de precisão e recorde)
3. **Alquimia Infinita** (combinação de elementos com inventário progressivo)
