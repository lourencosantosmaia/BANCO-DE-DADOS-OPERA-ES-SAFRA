# 🗄️ Modelagem de Banco de Dados - Operações Safra (`operacoes_safra`)

Este repositório contém a modelagem física, scripts DDL e dados DML para o banco de dados do **Sistema de Operações de Safra**. O projeto foi desenhado para gerenciar o recebimento de grãos em balanças agrícolas, garantindo integridade de dados, performance em consultas e relacionamentos estruturados.

---

## 📐 Estrutura do Banco de Dados

O banco de dados é composto pelas seguintes tabelas, relacionamentos e objetos:

### 📋 Tabelas Principais

1. **`usuarios`**: Controle de acesso de operadores do sistema.
2. **`produtores`**: Cadastro de produtores rurais, fazendas e cooperativas (com chave única de CPF/CNPJ).
3. **`commodities`**: Cadastro de grãos e suas respectivas variedades (Soja, Milho, Arroz, Trigo, etc.).
4. **`recebimentos`**: Tabela de fatos com o registro das pesagens (bruto, tara e líquido).

### ⚙️ Recursos Avançados Utilizados

- **Colunas Geradas (`GENERATED ALWAYS AS ... STORED`)**: O cálculo do **peso líquido** (`peso_bruto_kg` - `peso_tara_kg`) é feito diretamente pelo engine do MySQL, garantindo performance e consistência.
- **Validações (`CHECK Constraints`)**: Impede a inserção de registros inválidos (ex: tara maior que o peso bruto).
- **Chaves Estrangeiras (`FOREIGN KEY`)**: Garantia de integridade referencial com ações configuradas (`ON DELETE RESTRICT ON UPDATE CASCADE`).
- **Índices de Performance (`INDEX`)**: Indexação otimizada para buscas por datas, status e razões sociais.
- **View Otimizada (`vw_relatorio_operacoes_safra`)**: Visão consolidada para simplificar a geração de relatórios operacionais via `JOIN`.

---

## 🗂️ Modelo Relacional (Resumo)

```text
[usuarios]
  └── id_usuario (PK)

[produtores] ─── (1:N) ───┐
  └── id_produtor (PK)    │
                          ├──> [recebimentos]
[commodities] ── (1:N) ───┘      ├── id_ticket (PK)
  └── id_commodity (PK)          ├── fk_produtor (FK)
                                 └── fk_commodity (FK)
