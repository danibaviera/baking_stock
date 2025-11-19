# PROJETO: Sistema de Monitoramento de Estoque Inteligente - Padaria

## 📁 Estrutura dos Arquivos Criados

### Scripts SQL (Executar nesta ordem)
1. **01_create_database.sql** - Cria o banco de dados EstoquePadaria
2. **02_create_tables.sql** - Cria todas as 12 tabelas com constraints
3. **03_insert_data.sql** - Insere dados iniciais (45+ produtos)
4. **04_create_triggers.sql** - Cria 5 triggers para automação
5. **05_create_procedures.sql** - Cria 10 stored procedures
6. **06_queries_complex.sql** - 12 consultas complexas de exemplo
7. **07_create_views.sql** - Cria 11 views para dashboard
8. **08_create_jobs.sql** - Cria 4 SQL Agent Jobs
9. **09_create_indexes.sql** - Cria índices para otimização
10. **10_exemplo_uso.sql** - Script de demonstração completo
11. **comandos_uteis.sql** - Guia rápido de comandos

### Scripts Python
- **estoque_monitor.py** - Sistema completo de monitoramento
- **run_monitor.py** - Script com agendamento automático
- **requirements.txt** - Dependências Python

### Configuração
- **config.json** - Arquivo de configuração centralizado
- **install.bat** - Script de instalação automática (Windows)

### Documentação
- **README.md** - Documentação completa do projeto

## 🎯 Recursos Implementados

### ✅ Constraints SQL
- [x] PRIMARY KEY (em todas as tabelas)
- [x] FOREIGN KEY (12+ relacionamentos)
- [x] UNIQUE (8+ constraints)
- [x] NOT NULL (campos obrigatórios)
- [x] CHECK (15+ validações)
- [x] DEFAULT (valores padrão)

### ✅ Triggers (5)
1. **trg_AtualizarEstoque** - Atualiza estoque automaticamente
2. **trg_AlertaEstoqueBaixo** - Gera alertas de estoque
3. **trg_AlertaValidade** - Alerta produtos vencendo/vencidos
4. **trg_AuditoriaMovimentacoes** - Log de movimentações
5. **trg_AuditoriaProdutos** - Log de alterações em produtos

### ✅ Stored Procedures (10)
1. **sp_RegistrarEntrada** - Registra entrada de produto
2. **sp_RegistrarSaida** - Registra saída de produto
3. **sp_DescartarProdutoVencido** - Descarta produtos vencidos
4. **sp_RelatorioEstoqueBaixo** - Relatório de estoque baixo
5. **sp_RelatorioProdutosVencendo** - Produtos vencendo
6. **sp_RelatorioProdutosMaisConsumidos** - Top produtos consumidos
7. **sp_RelatorioDesperdicio** - Análise de desperdício
8. **sp_MonitorarPerformance** - Métricas de performance
9. **sp_ResolverAlerta** - Resolve alertas
10. **sp_ColetarMetricasPerformance** - Coleta métricas

### ✅ Views (11)
1. **vw_DashboardGeral** - Visão geral do sistema
2. **vw_ProdutosCriticos** - Produtos com estoque crítico
3. **vw_ProdutosVencendo** - Produtos próximos ao vencimento
4. **vw_TopProdutosConsumidos** - Mais consumidos
5. **vw_AnaliseDesperdicio** - Análise de desperdício
6. **vw_MovimentacoesRecentes** - Histórico recente
7. **vw_AlertasAtivos** - Alertas pendentes
8. **vw_PerformanceCategoria** - Performance por categoria
9. **vw_AnaliseQualidadeFornecedores** - Análise de fornecedores
10. **vw_LogAuditoriaRecente** - Log de auditoria
11. **vw_MetricsPerformance** - Métricas do sistema

### ✅ SQL Agent Jobs (4)
1. **Job_VerificarLotesVencendo** - A cada 6 horas
2. **Job_MonitorarEstoqueBaixo** - A cada 4 horas
3. **Job_ColetarMetricsPerformance** - Diário às 23:00
4. **Job_BackupManutencao** - Diário às 02:00

### ✅ Consultas Complexas
- [x] INNER JOIN (múltiplas tabelas)
- [x] Subconsultas aninhadas
- [x] DISTINCT
- [x] COUNT, AVG, MAX, MIN, SUM
- [x] GROUP BY, HAVING
- [x] ORDER BY
- [x] CASE WHEN
- [x] EXISTS, IN
- [x] ROW_NUMBER, PARTITION BY

### ✅ Sistema Python
- [x] Conexão com SQL Server (pyodbc)
- [x] Envio de email (SMTP)
- [x] Integração com Slack (Webhooks)
- [x] Integração com WhatsApp (Twilio API)
- [x] Agendamento automático (schedule)
- [x] Logging completo
- [x] Configuração via JSON

## 📊 Dados do Sistema

### Tabelas
- **12 Tabelas** relacionadas
- **45+ Produtos** pré-cadastrados
- **9 Categorias** de produtos
- **8 Unidades** de medida
- **5 Fornecedores** cadastrados
- **5 Usuários** de exemplo

### Produtos por Categoria
- Farinhas: 7 tipos
- Açúcares: 6 tipos
- Gorduras: 5 tipos
- Ovos e Laticínios: 6 tipos
- Fermentos: 3 tipos
- Condimentos: 5 tipos
- Frutas e Recheios: 5 tipos
- Chocolates: 5 tipos
- Essências: 3 tipos

## 🚀 Como Usar

### Instalação Rápida (Windows)
```bash
# Execute o script de instalação
install.bat
```

### Instalação Manual
```bash
# 1. Criar banco e tabelas
sqlcmd -S localhost -i 01_create_database.sql
sqlcmd -S localhost -d EstoquePadaria -i 02_create_tables.sql
sqlcmd -S localhost -d EstoquePadaria -i 03_insert_data.sql

# 2. Criar objetos do banco
sqlcmd -S localhost -d EstoquePadaria -i 04_create_triggers.sql
sqlcmd -S localhost -d EstoquePadaria -i 05_create_procedures.sql
sqlcmd -S localhost -d EstoquePadaria -i 07_create_views.sql
sqlcmd -S localhost -d EstoquePadaria -i 09_create_indexes.sql

# 3. Criar Jobs (requer permissões de sysadmin)
sqlcmd -S localhost -i 08_create_jobs.sql

# 4. Instalar Python
pip install -r requirements.txt

# 5. Configurar e executar
# Edite config.json com suas configurações
python run_monitor.py
```

### Teste Rápido
```bash
# Executar script de demonstração
sqlcmd -S localhost -d EstoquePadaria -i 10_exemplo_uso.sql
```

## 📈 Funcionalidades DBA

### Automação
- ✅ Atualização automática de estoque via triggers
- ✅ Geração automática de alertas
- ✅ Monitoramento em tempo real
- ✅ Jobs agendados para manutenção

### Monitoramento
- ✅ Dashboard em tempo real
- ✅ Alertas de estoque baixo/crítico
- ✅ Alertas de produtos vencendo/vencidos
- ✅ Métricas de performance do banco
- ✅ Log de auditoria completo

### Relatórios
- ✅ Estoque baixo/crítico
- ✅ Produtos vencendo
- ✅ Produtos mais consumidos
- ✅ Análise de desperdício
- ✅ Performance por categoria
- ✅ Qualidade de fornecedores

### Integração
- ✅ Email (SMTP)
- ✅ Slack (Webhooks)
- ✅ WhatsApp (Twilio API)
- ✅ Grafana (via queries SQL)

## 🎓 Conceitos DBA Demonstrados

### Design de Banco de Dados
- Normalização (3NF)
- Relacionamentos complexos
- Constraints completas
- Índices estratégicos

### Automação
- Triggers para integridade
- Stored Procedures para operações
- Views para simplificação
- Jobs para manutenção

### Performance
- Índices em colunas chave
- Views materializadas
- Consultas otimizadas
- Estatísticas atualizadas

### Segurança e Auditoria
- Log de todas operações
- Rastreamento de usuários
- Validações de dados
- Backup automático

### Monitoramento
- Métricas de performance
- Alertas automáticos
- Dashboards em tempo real
- Integridade de dados

## 📱 Alertas Configurados

### Tipos de Alertas
- 🔴 **CRITICO** - Ação imediata necessária
- 🟠 **ALTO** - Ação urgente requerida
- 🟡 **MEDIO** - Atenção necessária
- 🔵 **BAIXO** - Informativo

### Situações Monitoradas
- Estoque zerado
- Estoque crítico (< 50% do mínimo)
- Estoque baixo (< mínimo)
- Produtos vencidos
- Produtos vencendo (7 dias)

## 🔧 Manutenção

### Backups
- Automático via Job (02:00 diariamente)
- Manual via comandos_uteis.sql

### Limpeza de Dados
- Logs > 180 dias (automático)
- Alertas resolvidos > 60 dias (automático)
- Métricas > 90 dias (automático)

### Otimização
- Rebuild de índices (automático)
- Atualização de estatísticas (automático)
- Verificação de fragmentação

## 📊 Métricas Coletadas

### Performance
- Tamanho do banco de dados
- Número de conexões ativas
- Total de registros por tabela
- Alertas ativos

### Operacionais
- Total de movimentações
- Produtos cadastrados
- Lotes ativos
- Taxa de desperdício


