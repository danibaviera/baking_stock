<div align="center">

![Padaria](https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=1200&h=400&fit=crop)

# 🥖 Sistema de Monitoramento de Estoque Inteligente - Padaria (Intelligent Inventory Monitoring System - Bakery)

### 📊 O que é? (What is it?)
Um sistema completo e automatizado para gerenciar o estoque de padarias e confeitarias.
(A complete and automated system for managing inventory in bakeries and confectioneries.)

### 🎯 O que faz? (What it does?)
Controla entrada e saída de produtos, monitora validades, alerta sobre estoque baixo e gera relatórios automáticos.
(Controls product entry and exit, monitors expiration dates, alerts you about low stock and generates automatic reports.)

### 💡 Para que serve? (What is it for?)
Evita desperdícios, previne falta de produtos, organiza o estoque e ajuda na tomada de decisões do negócio.
(Avoids waste, prevents product shortages, organizes stock and helps in making business decisions.)

---

**Tecnologias:** SQL Server + Python | **Foco:** DBA (Database Administration)

</div>

## �📋 Características Principais

### Banco de Dados (SQL Server)
- ✅ **12 Tabelas** com relacionamentos complexos
- ✅ **Primary Keys, Foreign Keys, Unique, Not Null, Check, Default** constraints
- ✅ **5 Triggers** para automação de estoque e alertas
- ✅ **10 Stored Procedures** para operações e relatórios
- ✅ **11 Views** para dashboard e consultas otimizadas
- ✅ **4 SQL Agent Jobs** para monitoramento automatizado
- ✅ **15+ Índices** para otimização de performance
- ✅ **Consultas complexas** com JOIN, subconsultas, agregações (COUNT, AVG, MAX, MIN, SUM)

### Funcionalidades DBA

#### 1. **Automação com Triggers**
- Atualização automática de estoque em movimentações
- Geração automática de alertas de estoque baixo/crítico
- Alertas de produtos vencendo/vencidos
- Log de auditoria automático

#### 2. **SQL Agent Jobs**
- **Job_VerificarLotesVencendo**: Executa a cada 6 horas
- **Job_MonitorarEstoqueBaixo**: Executa a cada 4 horas
- **Job_ColetarMetricsPerformance**: Execução diária às 23:00
- **Job_BackupManutencao**: Backup e manutenção diária às 02:00

#### 3. **Monitoramento e Alertas**
- Sistema de alertas em tempo real
- Integração com Email, Slack e WhatsApp (via API)
- 5 níveis de criticidade: BAIXO, MÉDIO, ALTO, CRÍTICO
- Dashboard com métricas em tempo real

#### 4. **Rastreabilidade e Auditoria**
- Log completo de todas as operações
- Rastreamento de usuários
- Histórico de movimentações
- Controle de lotes (FIFO - First In, First Out)

### Produtos Cadastrados
O sistema vem com 45+ produtos pré-cadastrados para padaria:
- 7 tipos de **farinhas** (trigo, integral, centeio, aveia, etc.)
- 6 tipos de **açúcares** (refinado, cristal, mascavo, mel, etc.)
- 5 tipos de **gorduras** (manteigas, margarinas, óleos)
- 6 **ovos e laticínios**
- 3 tipos de **fermentos**
- 5 **condimentos e especiarias**
- 5 **frutas e recheios**
- 5 tipos de **chocolates e cacau**
- 3 **essências e aromatizantes**

## 🚀 Instalação

### Pré-requisitos
- SQL Server 2016+ (qualquer edição)
- Python 3.8+
- SQL Server Management Studio (SSMS) - recomendado
- ODBC Driver 17 for SQL Server

### ⚠️ Configuração de Segurança (FAÇA PRIMEIRO!)

**ANTES de instalar, configure suas credenciais:**

```bash
# 1. Copie o arquivo de configuração de exemplo
cp config.example.json config.json

# 2. Edite config.json com suas credenciais reais
notepad config.json  # Windows
# ou
nano config.json     # Linux/Mac

# 3. IMPORTANTE: Verifique se config.json está no .gitignore
git check-ignore config.json
# Deve retornar: config.json
```

### 1. Instalação Rápida (Windows)

Para instalação automática, execute:

```bash
# Navegue até o diretório do projeto
cd c:\sql

# Execute o instalador (instala banco de dados e dependências Python)
install.bat
```

O script `install.bat` irá:
- ✅ Criar o banco de dados
- ✅ Criar todas as tabelas
- ✅ Inserir dados iniciais (45+ produtos)
- ✅ Criar triggers e procedures
- ✅ Criar views e índices
- ✅ Configurar SQL Agent Jobs
- ✅ Instalar dependências Python

### 2. Instalação Manual (Passo a Passo)

#### 2.1. Configurar Banco de Dados

Execute os scripts SQL **nesta ordem exata**:

```powershell
# Navegue até o diretório do projeto
cd c:\sql

# 1. Criar banco de dados EstoquePadaria
sqlcmd -S localhost -i 01_create_database.sql

# 2. Criar 12 tabelas com constraints (PK, FK, Unique, Check, etc.)
sqlcmd -S localhost -d EstoquePadaria -i 02_create_tables.sql

# 3. Inserir dados iniciais (categorias, produtos, fornecedores, usuários)
sqlcmd -S localhost -d EstoquePadaria -i 03_insert_data.sql

# 4. Criar 5 triggers (automação de estoque e alertas)
sqlcmd -S localhost -d EstoquePadaria -i 04_create_triggers.sql

# 5. Criar 10 stored procedures (operações e relatórios)
sqlcmd -S localhost -d EstoquePadaria -i 05_create_procedures.sql

# 6. Criar 11 views (dashboard e consultas otimizadas)
sqlcmd -S localhost -d EstoquePadaria -i 07_create_views.sql

# 7. Criar índices para otimização de performance
sqlcmd -S localhost -d EstoquePadaria -i 09_create_indexes.sql

# 8. Criar 4 SQL Agent Jobs (monitoramento automático)
# ATENÇÃO: Requer permissões de sysadmin e SQL Server Agent rodando
sqlcmd -S localhost -i 08_create_jobs.sql
```

**Alternativa via SSMS (SQL Server Management Studio):**

1. Abra o **SQL Server Management Studio**
2. Conecte-se ao servidor (localhost)
3. Abra e execute cada script **na ordem acima**
4. Verifique as mensagens de sucesso após cada script

#### 2.2. Configurar Python

```powershell
# Certifique-se de estar no diretório do projeto
cd c:\sql

# Instalar dependências Python
pip install -r requirements.txt

# Dependências instaladas:
# - pyodbc (conexão com SQL Server)
# - requests (para Slack e WhatsApp API)
# - schedule (agendamento de tarefas)
# - flask (opcional, para interface web)
```

#### 2.3. Configurar Credenciais

```powershell
# Copiar arquivo de exemplo para config.json
copy config.example.json config.json

# Editar config.json com suas credenciais
notepad config.json
```

**Configure no `config.json`:**

```json
{
  "database": {
    "server": "localhost",
    "database": "EstoquePadaria",
    "username": null,          // null para Windows Authentication
    "password": null
  },
  "email": {
    "enabled": true,
    "smtp_server": "smtp.gmail.com",
    "smtp_port": 587,
    "usuario": "seuemail@gmail.com",
    "senha": "sua_senha_app"   // Use App Password do Gmail
  },
  "slack": {
    "enabled": false,
    "webhook_url": "https://hooks.slack.com/services/YOUR/WEBHOOK/URL"
  }
}
```

### 3. Testar o Sistema

```powershell
# Executar script de demonstração (testa todas as funcionalidades)
sqlcmd -S localhost -d EstoquePadaria -i 10_exemplo_uso.sql
```

Este script irá:
- Mostrar dashboard geral
- Registrar entrada e saída de produtos
- Verificar produtos críticos e vencendo
- Mostrar alertas ativos
- Gerar relatórios de desperdício
- Executar consultas complexas

### 4. Executar Monitoramento

```powershell
# Opção 1: Executar monitoramento com agendamento automático
python run_monitor.py

# Opção 2: Executar uma única vez (sem agendamento)
python estoque_monitor.py

```

**O que `run_monitor.py` faz:**
- 🔄 Monitora o banco de dados automaticamente
- ⏰ Executa verificações a cada 30 minutos (configurável)
- 📧 Envia alertas por email quando detecta problemas
- 💬 Envia notificações no Slack (se configurado)
- 📱 Envia mensagens via WhatsApp para alertas críticos (se configurado)
- 📊 Gera relatórios automáticos

**Output esperado:**
```
============================================================
SISTEMA DE MONITORAMENTO DE ESTOQUE - PADARIA
============================================================
Configurações carregadas de: config.json
Intervalo de monitoramento: 30 minutos
Email: Ativado
Slack: Desativado
WhatsApp: Desativado
============================================================

Executando primeira verificação...
2025-11-19 10:30:00 - INFO - Conectado ao banco de dados: EstoquePadaria
2025-11-19 10:30:01 - INFO - Dashboard: {...}
2025-11-19 10:30:01 - INFO - Alertas pendentes: 3
2025-11-19 10:30:01 - INFO - Produtos críticos: 5
2025-11-19 10:30:01 - INFO - Produtos vencendo: 2
2025-11-19 10:30:02 - INFO - Email enviado para gestor@padaria.com
2025-11-19 10:30:02 - INFO - Monitoramento concluído com sucesso

Monitoramento iniciado. Próxima execução em 30 minutos.
Pressione Ctrl+C para sair...
```

### 5. Agendar Execução Automática (Windows)

Para que o monitoramento rode automaticamente ao iniciar o Windows:

```powershell
# Opção 1: Usar Task Scheduler do Windows
# 1. Abra o "Agendador de Tarefas" (Task Scheduler)
# 2. Criar Tarefa Básica
# 3. Nome: "Monitoramento Estoque Padaria"
# 4. Gatilho: Na inicialização
# 5. Ação: Iniciar programa
# 6. Programa: python
# 7. Argumentos: C:\sql\run_monitor.py
# 8. Iniciar em: C:\sql

# Opção 2: Usar SQL Agent Jobs (já configurado no script 08)
# Os Jobs SQL Agent rodam automaticamente se o serviço estiver ativo
```

## 📊 Estrutura do Banco de Dados

### Tabelas Principais

1. **Categorias** - Categorização de produtos
2. **Fornecedores** - Cadastro de fornecedores
3. **UnidadesMedida** - Unidades (KG, L, UN, etc.)
4. **Produtos** - Cadastro de produtos com estoque
5. **Lotes** - Controle de validade por lote
6. **Usuarios** - Usuários do sistema
7. **Movimentacoes** - Histórico de entradas/saídas
8. **Alertas** - Sistema de alertas
9. **LogAuditoria** - Auditoria completa
10. **MonitoramentoPerformance** - Métricas do banco

### Relacionamentos
```
Categorias 1:N Produtos
UnidadesMedida 1:N Produtos
Fornecedores 1:N Lotes
Produtos 1:N Lotes
Produtos 1:N Movimentacoes
Usuarios 1:N Movimentacoes
Lotes 1:N Movimentacoes
```

## 🔧 Como Usar o Sistema

Após a instalação, você pode usar o sistema de várias formas:

### 💻 Uso via SQL (Terminal ou SSMS)

#### 1. Consultar Dashboard Geral

```sql
-- Ver resumo geral do sistema
SELECT * FROM vw_DashboardGeral;

-- Resultado mostra:
-- - Total de produtos ativos
-- - Produtos com estoque baixo
#### 2. Registrar Entrada de Produto

```sql
-- Exemplo: Entrada de 50kg de Farinha de Trigo
EXEC sp_RegistrarEntrada 
    @id_produto = 1,                    -- ID do produto (1 = Farinha de Trigo Tipo 1)
    @numero_lote = 'LT-FT1-2025-010',   -- Número único do lote
    @id_fornecedor = 1,                 -- ID do fornecedor (1 = Moinho São José)
    @quantidade = 50.0,                 -- Quantidade em KG
    @data_validade = '2025-06-30',      -- Data de validade
    @preco_compra = 3.20,               -- Preço por KG
    @id_usuario = 1,                    -- ID do usuário que registrou
    @observacao = 'Entrega matinal';    -- Observação (opcional)

-- Resultado: 'Entrada registrada com sucesso!'
-- O estoque será atualizado automaticamente pelo trigger
```

#### 3. Registrar Saída de Produto (Consumo)

```sql
-- Exemplo: Consumo de 15kg de farinha para produção
EXEC sp_RegistrarSaida 
    @id_produto = 1,                           -- ID do produto
    @quantidade = 15.5,                        -- Quantidade consumida
    @id_usuario = 3,                           -- ID do usuário (João Padeiro)
    @motivo = 'Produção de 100 pães franceses'; -- Motivo da saída

-- O sistema usa FIFO (First In, First Out) automaticamente
-- Busca o lote mais antigo com estoque disponível
```

#### 4. Ver Produtos com Estoque Crítico

```sql
-- Listar produtos que precisam de reabastecimento
SELECT * FROM vw_ProdutosCriticos 
ORDER BY percentual_estoque ASC;

-- Mostra:
-- - Nome do produto
-- - Estoque atual vs. mínimo
-- - Nível de criticidade (ZERADO, CRÍTICO, BAIXO)
-- - Última movimentação
```

#### 5. Ver Produtos Vencendo

```sql
-- Produtos que vencem nos próximos 7 dias
SELECT * FROM vw_ProdutosVencendo 
WHERE dias_ate_vencimento <= 7
ORDER BY dias_ate_vencimento ASC;

-- Mostra lotes com:
-- - Dias até vencimento
-- - Quantidade em risco
-- - Prioridade (VENCIDO, URGENTE, ATENÇÃO)
```

#### 6. Gerar Relatórios

```sql
-- Relatório de estoque baixo
EXEC sp_RelatorioEstoqueBaixo;

-- Produtos mais consumidos (últimos 30 dias)
EXEC sp_RelatorioProdutosMaisConsumidos;

-- Análise de desperdício (últimos 3 meses)
EXEC sp_RelatorioDesperdicio;

-- Produtos vencendo nos próximos 15 dias
EXEC sp_RelatorioProdutosVencendo @dias = 15;
```

### 🐍 Uso via Python

#### Script Básico de Consulta

```python
from estoque_monitor import EstoqueDatabase

# Conectar ao banco
db = EstoqueDatabase('localhost', 'EstoquePadaria')
db.connect()

# Buscar produtos críticos
produtos_criticos = db.get_produtos_estoque_baixo()
print(f"Produtos críticos: {len(produtos_criticos)}")

for produto in produtos_criticos:
    print(f"- {produto['nome_produto']}: {produto['estoque_atual']} {produto['unidade']}")

# Buscar alertas pendentes
alertas = db.get_alertas_pendentes()
print(f"\nAlertas pendentes: {len(alertas)}")

db.disconnect()
```

#### Registrar Movimentação via Python

```python
from estoque_monitor import EstoqueDatabase

db = EstoqueDatabase('localhost', 'EstoquePadaria')
db.connect()

# Registrar entrada
resultado = db.registrar_entrada(
    id_produto=1,
    numero_lote='LT-2025-PYTHON-001',
    id_fornecedor=1,
    quantidade=25.0,
    data_validade='2025-06-30',
    preco_compra=3.50,
    id_usuario=1,
    observacao='Entrada via Python'
)
print(resultado)

# Registrar saída
resultado = db.registrar_saida(
    id_produto=1,
    quantidade=5.0,
    id_usuario=3,
    motivo='Teste via Python'
)
print(resultado)

db.disconnect()
```

### 📊 Consultas Úteis para o Dia a Dia

```sql
-- Ver estoque atual de todos os produtos
SELECT 
    p.nome_produto,
    c.nome_categoria,
    p.estoque_atual,
    p.estoque_minimo,
    u.sigla AS unidade,
    CASE 
        WHEN p.estoque_atual = 0 THEN '🔴 ZERADO'
        WHEN p.estoque_atual <= p.estoque_minimo * 0.5 THEN '🟠 CRÍTICO'
        WHEN p.estoque_atual <= p.estoque_minimo THEN '🟡 BAIXO'
        ELSE '🟢 OK'
    END AS status
FROM Produtos p
INNER JOIN Categorias c ON p.id_categoria = c.id_categoria
INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
WHERE p.ativo = 1
ORDER BY c.nome_categoria, p.nome_produto;

-- Ver últimas 20 movimentações
SELECT TOP 20
    m.tipo_movimentacao,
    p.nome_produto,
    m.quantidade,
    u.sigla AS unidade,
    us.nome_usuario,
    m.data_movimentacao,
    m.motivo
FROM Movimentacoes m
INNER JOIN Produtos p ON m.id_produto = p.id_produto
INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
INNER JOIN Usuarios us ON m.id_usuario = us.id_usuario
ORDER BY m.data_movimentacao DESC;

-- Ver valor total do estoque por categoria
SELECT 
    c.nome_categoria,
    COUNT(p.id_produto) AS total_produtos,
    SUM(p.estoque_atual * p.preco_unitario) AS valor_total,
    AVG(p.preco_unitario) AS preco_medio
FROM Categorias c
INNER JOIN Produtos p ON c.id_categoria = p.id_categoria
WHERE p.ativo = 1
GROUP BY c.nome_categoria
ORDER BY valor_total DESC;
```

### 🔔 Sistema de Alertas

O sistema gera alertas automaticamente para:

| Tipo de Alerta | Quando é Gerado | Nível de Criticidade |
|----------------|-----------------|---------------------|
| **ESTOQUE_ZERADO** | Produto fica sem estoque | 🔴 CRÍTICO |
| **ESTOQUE_CRITICO** | Estoque < 50% do mínimo | 🔴 CRÍTICO |
| **ESTOQUE_BAIXO** | Estoque ≤ mínimo | 🟡 MÉDIO |
| **PRODUTO_VENCIDO** | Lote passou da validade | 🔴 CRÍTICO |
| **PRODUTO_VENCENDO** | Lote vence em ≤ 7 dias | 🟠 ALTO |

**Consultar alertas ativos:**

```sql
SELECT * FROM vw_AlertasAtivos 
ORDER BY ordem_prioridade, horas_desde_alerta DESC;
```

**Resolver um alerta:**

```sql
EXEC sp_ResolverAlerta 
    @id_alerta = 5,      -- ID do alerta
    @id_usuario = 1;     -- Quem resolveu
```

## � Integração com Grafana

### Pré-requisitos
- Grafana instalado ([Download Grafana](https://grafana.com/grafana/download))
- Plugin Microsoft SQL Server habilitado

### 1. Instalar e Configurar Grafana

```bash
# Windows (via Chocolatey)
choco install grafana

# Ou baixe o instalador do site oficial
# https://grafana.com/grafana/download

# Iniciar Grafana
# Acesse: http://localhost:3000
# Login padrão: admin / admin
```

### 2. Configurar Data Source (SQL Server)

1. **Acesse Grafana**: `http://localhost:3000`
2. **Menu** → **Configuration** → **Data Sources**
3. **Add data source** → **Microsoft SQL Server**
4. **Configure a conexão**:
   ```
   Name: EstoquePadaria
   Host: localhost:1433
   Database: EstoquePadaria
   Authentication: Windows Authentication (ou SQL Server Authentication)
   ```
5. **Test & Save**

### 3. Dashboards Recomendados

#### 📈 Dashboard 1: Visão Geral do Estoque

Crie painéis usando estas queries:

**Painel: Total de Produtos Ativos**
```sql
SELECT COUNT(*) as total_produtos
FROM Produtos
WHERE ativo = 1;
```

**Painel: Produtos em Estado Crítico**
```sql
SELECT 
    COUNT(CASE WHEN estoque_atual = 0 THEN 1 END) as zerados,
    COUNT(CASE WHEN estoque_atual > 0 AND estoque_atual <= estoque_minimo * 0.5 THEN 1 END) as criticos,
    COUNT(CASE WHEN estoque_atual > estoque_minimo * 0.5 AND estoque_atual <= estoque_minimo THEN 1 END) as baixos
FROM Produtos
WHERE ativo = 1;
```

**Painel: Valor Total do Estoque por Categoria**
```sql
SELECT 
    c.nome_categoria,
    SUM(p.estoque_atual * p.preco_unitario) AS valor_total
FROM Categorias c
INNER JOIN Produtos p ON c.id_categoria = p.id_categoria
WHERE p.ativo = 1
GROUP BY c.nome_categoria
ORDER BY valor_total DESC;
```

#### 🚨 Dashboard 2: Alertas e Monitoramento

**Painel: Alertas por Tipo e Criticidade**
```sql
SELECT 
    tipo_alerta,
    nivel_criticidade,
    COUNT(*) as total
FROM Alertas
WHERE status = 'PENDENTE'
GROUP BY tipo_alerta, nivel_criticidade;
```

**Painel: Produtos Vencendo (Timeline)**
```sql
SELECT 
    p.nome_produto,
    l.numero_lote,
    l.data_validade,
    DATEDIFF(day, GETDATE(), l.data_validade) as dias_restantes,
    l.quantidade_disponivel
FROM Lotes l
INNER JOIN Produtos p ON l.id_produto = p.id_produto
WHERE l.quantidade_disponivel > 0 
  AND l.data_validade > GETDATE()
  AND DATEDIFF(day, GETDATE(), l.data_validade) <= 30
ORDER BY l.data_validade ASC;
```

#### 📉 Dashboard 3: Análise de Consumo

**Painel: Top 10 Produtos Mais Consumidos**
```sql
SELECT TOP 10
    p.nome_produto,
    SUM(m.quantidade) as total_consumido,
    u.sigla as unidade
FROM Movimentacoes m
INNER JOIN Produtos p ON m.id_produto = p.id_produto
INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
WHERE m.tipo_movimentacao = 'SAIDA'
  AND m.data_movimentacao >= DATEADD(day, -30, GETDATE())
GROUP BY p.nome_produto, u.sigla
ORDER BY total_consumido DESC;
```

**Painel: Movimentações ao Longo do Tempo**
```sql
SELECT 
    CAST(data_movimentacao AS DATE) as data,
    tipo_movimentacao,
    COUNT(*) as total_movimentacoes
FROM Movimentacoes
WHERE data_movimentacao >= DATEADD(day, -30, GETDATE())
GROUP BY CAST(data_movimentacao AS DATE), tipo_movimentacao
ORDER BY data;
```

#### 💰 Dashboard 4: Análise Financeira

**Painel: Valor de Desperdício (Últimos 90 dias)**
```sql
SELECT 
    CAST(m.data_movimentacao AS DATE) as data,
    SUM(m.quantidade * p.preco_unitario) as valor_desperdicio
FROM Movimentacoes m
INNER JOIN Produtos p ON m.id_produto = p.id_produto
WHERE m.tipo_movimentacao = 'SAIDA'
  AND m.motivo LIKE '%descarte%'
  AND m.data_movimentacao >= DATEADD(day, -90, GETDATE())
GROUP BY CAST(m.data_movimentacao AS DATE)
ORDER BY data;
```

### 4. Views Prontas para Grafana

O sistema já possui 11 views otimizadas que podem ser usadas diretamente:

| View | Descrição | Uso no Grafana |
|------|-----------|----------------|
| `vw_DashboardGeral` | Métricas gerais do sistema | Painel de KPIs |
| `vw_ProdutosCriticos` | Produtos com estoque crítico | Tabela de alertas |
| `vw_ProdutosVencendo` | Lotes próximos ao vencimento | Timeline / Tabela |
| `vw_TopProdutosConsumidos` | Produtos mais usados | Gráfico de barras |
| `vw_AnaliseDesperdicio` | Análise de perdas | Gráfico de linha |
| `vw_PerformanceCategoria` | Métricas por categoria | Gráfico de pizza |
| `vw_AlertasAtivos` | Alertas pendentes | Tabela com criticidade |
| `vw_EstoqueAtual` | Estoque em tempo real | Tabela / Gauge |
| `vw_MovimentacoesRecentes` | Últimas transações | Tabela de log |
| `vw_FornecedoresMaisUsados` | Ranking de fornecedores | Gráfico de barras |
| `vw_UsuariosAtivos` | Atividade dos usuários | Tabela |

**Exemplo de uso de view no Grafana:**

```sql
-- Simplesmente selecione a view
SELECT * FROM vw_DashboardGeral;

-- Ou com filtros personalizados
SELECT * FROM vw_ProdutosCriticos 
WHERE nivel_criticidade = 'CRÍTICO';
```

### 5. Configurar Alertas no Grafana

1. **Crie um painel de alertas**
2. **Configure regras de alerta**:
   - Estoque crítico: quando `estoque_atual < estoque_minimo * 0.5`
   - Produtos vencendo: quando `dias_ate_vencimento <= 3`
   - Valor do estoque: quando `valor_total < threshold`

3. **Configure notificações**:
   - Email
   - Slack
   - Webhook
   - Telegram

### 6. Refresh Automático

Configure refresh automático nos dashboards:
- **5 segundos**: Alertas críticos
- **30 segundos**: Estoque atual
- **5 minutos**: Análises e relatórios
- **1 hora**: Dados históricos

### 7. Variáveis do Dashboard

Crie variáveis para filtros dinâmicos:

**Variável: Categoria**
```sql
SELECT DISTINCT nome_categoria 
FROM Categorias 
ORDER BY nome_categoria;
```

**Variável: Período**
- Hoje
- Últimos 7 dias
- Últimos 30 dias
- Últimos 90 dias
- Personalizado

### 8. Exportar e Compartilhar

- **Snapshot**: Compartilhe estado atual do dashboard
- **Export JSON**: Backup da configuração
- **Share**: Gere link público (se habilitado)
- **PDF**: Exporte relatórios em PDF

### 🎨 Exemplo de Dashboard Completo

```
┌─────────────────────────────────────────────────────────┐
│  📊 ESTOQUE PADARIA - MONITORAMENTO EM TEMPO REAL      │
├─────────────────────────────────────────────────────────┤
│  KPIs:                                                  │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ │
│  │   45     │ │    8     │ │   3      │ │  R$ 12K  │ │
│  │ Produtos │ │ Críticos │ │ Vencendo │ │  Valor   │ │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘ │
├─────────────────────────────────────────────────────────┤
│  📈 Estoque por Categoria (Gráfico Pizza)              │
│  🚨 Alertas Pendentes (Tabela)                         │
│  📊 Top 10 Consumidos (Gráfico Barras)                 │
│  💰 Valor Total por Categoria (Gráfico Linha)          │
│  ⏰ Produtos Vencendo (Timeline)                        │
└─────────────────────────────────────────────────────────┘
```

### 🔗 Links Úteis

- [Grafana Documentation](https://grafana.com/docs/)
- [SQL Server Data Source](https://grafana.com/docs/grafana/latest/datasources/mssql/)
- [Dashboard Best Practices](https://grafana.com/docs/grafana/latest/dashboards/)
- [Alerting Guide](https://grafana.com/docs/grafana/latest/alerting/)

### 🔍 Comandos Úteis

```sql
-- Ver todos os comandos disponíveis
-- Execute o arquivo completo:
sqlcmd -S localhost -d EstoquePadaria -i comandos_uteis.sql

-- Listar todos os produtos
SELECT * FROM Produtos ORDER BY nome_produto;

-- Listar todas as categorias
SELECT * FROM Categorias;

-- Listar todos os fornecedores
SELECT * FROM Fornecedores;

-- Listar todos os usuários
SELECT nome_usuario, tipo_usuario, email FROM Usuarios;

-- Ver histórico de um produto específico
SELECT * FROM Movimentacoes 
WHERE id_produto = 1 
ORDER BY data_movimentacao DESC;
```

## 📊 Estrutura do Banco de Dados

### Tabelas Principais (12 tabelas)

1. **Categorias** - Categorização de produtos (FARINHAS, AÇÚCARES, etc.)
2. **Fornecedores** - Cadastro de fornecedores com CNPJ e contato
3. **UnidadesMedida** - Unidades (KG, L, UN, etc.)
4. **Produtos** - Cadastro de produtos com estoque e preços
5. **Lotes** - Controle de validade e rastreamento (FIFO)
6. **Usuarios** - Usuários do sistema (ADMIN, GESTOR, CHEF, OPERADOR)
7. **Movimentacoes** - Histórico completo de entradas/saídas
8. **Alertas** - Sistema de alertas automáticos
9. **LogAuditoria** - Auditoria completa de todas as operações
10. **MonitoramentoPerformance** - Métricas do banco de dados
11. **Categorias** - Agrupamento de produtos
12. **UnidadesMedida** - Medidas padrão

### Relacionamentos Principais

```
Categorias (1) ─────► (N) Produtos
UnidadesMedida (1) ──► (N) Produtos
Fornecedores (1) ────► (N) Lotes
Produtos (1) ────────► (N) Lotes
Produtos (1) ────────► (N) Movimentacoes
Usuarios (1) ────────► (N) Movimentacoes
Lotes (1) ───────────► (N) Movimentacoes
```

### Constraints Implementadas

✅ **PRIMARY KEY** - Todas as tabelas  
✅ **FOREIGN KEY** - 12+ relacionamentos  
✅ **UNIQUE** - 8+ constraints (ex: CNPJ, email, número de lote)  
✅ **NOT NULL** - Campos obrigatórios  
✅ **CHECK** - 15+ validações (ex: estoque ≥ 0, preço ≥ 0, email válido)  
✅ **DEFAULT** - Valores padrão (ex: data_criacao = GETDATE())

## 🤖 Automação com SQL Agent Jobs

O sistema possui 4 Jobs que rodam automaticamente:

| Job | Frequência | O que faz |
|-----|-----------|-----------|
| **Job_VerificarLotesVencendo** | A cada 6 horas | Verifica lotes vencidos/vencendo e gera alertas |
| **Job_MonitorarEstoqueBaixo** | A cada 4 horas | Monitora estoques baixos e resolve alertas |
| **Job_ColetarMetricsPerformance** | Diário às 23:00 | Coleta métricas de performance do banco |
| **Job_BackupManutencao** | Diário às 02:00 | Faz backup e manutenção (rebuild índices) |

**Verificar status dos Jobs:**

```sql
SELECT * FROM vw_DashboardGeral;

-- Produtos críticos
SELECT * FROM vw_ProdutosCriticos;

-- Produtos vencendo
SELECT * FROM vw_ProdutosVencendo;

-- Top produtos consumidos
SELECT * FROM vw_TopProdutosConsumidos;

-- Análise de desperdício
SELECT * FROM vw_AnaliseDesperdicio;
```

### Relatórios
```sql
-- Relatório de estoque baixo
EXEC sp_RelatorioEstoqueBaixo;

-- Relatório de produtos vencendo (próximos 7 dias)
EXEC sp_RelatorioProdutosVencendo @dias = 7;

-- Produtos mais consumidos (últimos 30 dias)
EXEC sp_RelatorioProdutosMaisConsumidos;

-- Análise de desperdício
EXEC sp_RelatorioDesperdicio;
```

## 📈 Dashboard e Visualização com Grafana

O sistema está otimizado para visualização de dados através do **Grafana**, uma poderosa ferramenta open-source de monitoramento e observabilidade.

### Por que Grafana?

- ✅ **Open Source** e gratuito
- ✅ **Tempo Real** - Dashboards atualizados automaticamente
- ✅ **Alertas Nativos** - Sistema robusto de notificações
- ✅ **Multiplataforma** - Windows, Linux, macOS, Docker
- ✅ **Personalização Total** - Controle completo dos painéis
- ✅ **SQL Server Integration** - Plugin nativo otimizado

### Recursos Disponíveis

O projeto já fornece:
- 📊 **11 Views otimizadas** para dashboards
- 🔍 **Queries prontas** para 4 dashboards completos
- 📈 **KPIs em tempo real** (estoque, alertas, consumo)
- 🚨 **Sistema de alertas** configurável
- 💰 **Análises financeiras** (desperdício, valor do estoque)
- 📉 **Tendências temporais** (consumo, movimentações)

### Como Integrar

Veja a seção completa [**📊 Integração com Grafana**](#-integração-com-grafana) acima para:
1. Instalação e configuração do Grafana
2. Conexão com SQL Server
3. Criação de 4 dashboards prontos
4. Configuração de alertas e notificações
5. Exemplos práticos com queries SQL

### Views Prontas para Usar

| View | Tipo de Visualização |
|------|---------------------|
| `vw_DashboardGeral` | Stat Panels (KPIs) |
| `vw_ProdutosCriticos` | Table + Gauge |
| `vw_ProdutosVencendo` | Timeline / Table |
| `vw_TopProdutosConsumidos` | Bar Chart |
| `vw_AnaliseDesperdicio` | Time Series |
| `vw_PerformanceCategoria` | Pie Chart |
| `vw_AlertasAtivos` | Table com cores |
| `vw_EstoqueAtual` | Gauge / Table |
| `vw_MovimentacoesRecentes` | Logs Panel |

📖 **Documentação completa do Grafana:** [grafana.com/docs](https://grafana.com/docs/)

## 🔔 Sistema de Alertas

### Tipos de Alertas
- **ESTOQUE_BAIXO**: Produto abaixo do mínimo
- **ESTOQUE_CRITICO**: Produto abaixo de 50% do mínimo
- **ESTOQUE_ZERADO**: Produto sem estoque
- **PRODUTO_VENCENDO**: Lote vencendo em 7 dias ou menos
- **PRODUTO_VENCIDO**: Lote vencido

### Níveis de Criticidade
- **BAIXO**: Informativo
- **MEDIO**: Atenção necessária
- **ALTO**: Ação urgente requerida
- **CRITICO**: Ação imediata necessária

### Canais de Notificação
- ✉️ **Email**: Relatórios formatados em HTML
- 💬 **Slack**: Mensagens em tempo real
- 📱 **WhatsApp**: Alertas via Twilio API

## 🔒 Segurança e Auditoria

- Todas as operações são registradas na tabela `LogAuditoria`
- Rastreamento de usuário em todas as movimentações
- Constraints para garantir integridade dos dados
- Triggers para evitar inconsistências

## 📝 Consultas Complexas Disponíveis

O arquivo `06_queries_complex.sql` contém 12 consultas complexas demonstrando:
- INNER JOIN com múltiplas tabelas
- Subconsultas correlacionadas
- Funções de agregação (COUNT, AVG, MAX, MIN, SUM)
- DISTINCT
- Consultas aninhadas
- CASE statements
- CTEs (Common Table Expressions)

## 🚨 Troubleshooting

### SQL Server Agent não está iniciando
```sql
-- Verificar status
EXEC xp_servicecontrol 'QueryState', 'SQLServerAGENT'

-- Iniciar via serviços do Windows
-- services.msc -> SQL Server Agent -> Iniciar
```

### Erro de conexão Python

**O que é ODBC?**

ODBC (Open Database Connectivity) é uma interface padrão que permite que aplicações (como Python) se conectem a diferentes bancos de dados de forma unificada. O **ODBC Driver** funciona como uma "ponte" entre o Python e o SQL Server, traduzindo os comandos da aplicação para a linguagem que o banco de dados entende.

**Por que preciso do ODBC Driver?**
- Sem o driver, o Python não consegue se comunicar com o SQL Server
- É necessário para a biblioteca `pyodbc` funcionar corretamente
- Cada banco de dados (SQL Server, MySQL, PostgreSQL) requer seu próprio driver

**Como resolver erros de conexão:**

```bash
# 1. Verificar se o driver ODBC está instalado
odbcad32.exe

# 2. Baixar e instalar o ODBC Driver 17 for SQL Server
# Download: https://learn.microsoft.com/sql/connect/odbc/download-odbc-driver-for-sql-server

# 3. Após instalar, reinicie o terminal e teste novamente
python estoque_monitor.py
```

**Mensagens de erro comuns:**

| Erro | Causa | Solução |
|------|-------|---------|
| `[Microsoft][ODBC Driver Manager] Data source name not found` | Driver não instalado | Instale ODBC Driver 17 |
| `[08001] Unable to connect` | SQL Server não está rodando | Inicie o serviço SQL Server |
| `Login failed for user` | Credenciais incorretas | Verifique `config.json` |
| `Named Pipes Provider: Could not open connection` | Servidor incorreto | Verifique nome do servidor |

### Jobs não executam
```sql
-- Verificar histórico de execução
SELECT * FROM msdb.dbo.sysjobhistory ORDER BY run_date DESC, run_time DESC;

-- Habilitar job
EXEC msdb.dbo.sp_update_job @job_name = 'Job_VerificarLotesVencendo', @enabled = 1;
```

## 📚 Documentação Adicional

- [SQL Server Documentation](https://docs.microsoft.com/sql/)
- [pyodbc Documentation](https://github.com/mkleehammer/pyodbc/wiki)
- [Twilio WhatsApp API](https://www.twilio.com/docs/whatsapp)
- [Slack Incoming Webhooks](https://api.slack.com/messaging/webhooks)

## 🤝 Projeto criado pois gosto de fazer pão, comer pão e tudo que envolva o universo da panificação! 

Projeto educacional com boas práticas de DBA. (Pelo menos uma tentativa de boas práticas de DBA hehe).

---

**Desenvolvido com foco em Database Administration** 🗄️
