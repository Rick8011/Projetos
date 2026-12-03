# LojaBase ERP & PDV (Modelo Estilo MarketUP)

Estrutura base completa de sistema de gestão comercial com Frente de Caixa (PDV), controle de estoque, financeiro/caixa e cadastro de clientes.

## Estrutura do Projeto

- `frontend/index.html` — Sistema completo interativo (PDV, Estoque, Caixa/Financeiro, Clientes e Recibo).
- `database/schema.sql` — Modelagem SQL PostgreSQL com 8 tabelas (`users`, `customers`, `products`, `stock_movements`, `cash_registers`, `sales`, `sale_items`, `cash_movements`).

## Módulos Inclusos

1. **PDV (Frente de Caixa)**: Busca por nome/SKU, seleção de cliente, carrinho, desconto, formas de pagamento (Dinheiro com cálculo de troco, PIX, Crédito, Débito), baixa automática de estoque e geração de cupom não-fiscal.
2. **Estoque & Produtos**: Cadastro de produtos, cálculo de margem de lucro, alerta de estoque baixo/esgotado e reposição rápida com histórico.
3. **Caixa & Financeiro**: Saldo em caixa, indicadores de vendas e lucro bruto, lançamentos de suprimento/sangria e histórico de vendas.
4. **Clientes**: Cadastro de clientes integrado ao PDV.
