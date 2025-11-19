-- ========================================
-- COMANDOS ÚTEIS - SISTEMA DE ESTOQUE
-- Guia rápido de comandos para administração
-- ========================================

USE EstoquePadaria;
GO

-- ========================================
-- CONSULTAS RÁPIDAS
-- ========================================

-- Ver todos os produtos
SELECT 
    p.id_produto,
    p.nome_produto,
    c.nome_categoria,
    p.estoque_atual,
    p.estoque_minimo,
    u.sigla AS unidade,
    p.preco_unitario
FROM Produtos p
INNER JOIN Categorias c ON p.id_categoria = c.id_categoria
INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
WHERE p.ativo = 1
ORDER BY c.nome_categoria, p.nome_produto;

-- Ver dashboard resumido
SELECT * FROM vw_DashboardGeral;

-- Ver alertas pendentes
SELECT * FROM vw_AlertasAtivos ORDER BY ordem_prioridade;

-- Ver produtos críticos
SELECT * FROM vw_ProdutosCriticos;

-- Ver produtos vencendo
SELECT * FROM vw_ProdutosVencendo;

-- ========================================
-- OPERAÇÕES COMUNS
-- ========================================

-- Registrar entrada de produto
EXEC sp_RegistrarEntrada 
    @id_produto = 1,              -- ID do produto
    @numero_lote = 'LT-2025-XXX', -- Número do lote
    @id_fornecedor = 1,           -- ID do fornecedor
    @quantidade = 100.0,          -- Quantidade
    @data_validade = '2025-12-31',-- Data de validade
    @preco_compra = 3.50,         -- Preço de compra
    @id_usuario = 1,              -- ID do usuário
    @observacao = 'Observação';   -- Opcional

-- Registrar saída de produto
EXEC sp_RegistrarSaida 
    @id_produto = 1,              -- ID do produto
    @quantidade = 10.0,           -- Quantidade
    @id_usuario = 3,              -- ID do usuário
    @motivo = 'Produção';         -- Opcional

-- Descartar produto vencido
EXEC sp_DescartarProdutoVencido 
    @id_lote = 1,                 -- ID do lote
    @id_usuario = 1,              -- ID do usuário
    @motivo = 'Produto vencido';  -- Opcional

-- Resolver alerta
EXEC sp_ResolverAlerta 
    @id_alerta = 1,               -- ID do alerta
    @id_usuario = 1;              -- ID do usuário

-- ========================================
-- RELATÓRIOS
-- ========================================

-- Relatório de estoque baixo
EXEC sp_RelatorioEstoqueBaixo;

-- Relatório de produtos vencendo (próximos 7 dias)
EXEC sp_RelatorioProdutosVencendo @dias = 7;

-- Produtos mais consumidos (últimos 30 dias)
EXEC sp_RelatorioProdutosMaisConsumidos;

-- Análise de desperdício
EXEC sp_RelatorioDesperdicio;

-- ========================================
-- MANUTENÇÃO
-- ========================================

-- Coletar métricas de performance
EXEC sp_MonitorarPerformance;

-- Ver métricas coletadas
SELECT 
    tipo_metrica,
    valor_metrica,
    descricao,
    data_coleta
FROM vw_MetricsPerformance
WHERE ordem = 1
ORDER BY data_coleta DESC;

-- Limpar dados antigos (manual)
-- ATENÇÃO: Execute com cuidado!

-- Limpar logs de auditoria com mais de 180 dias
-- DELETE FROM LogAuditoria WHERE data_operacao < DATEADD(day, -180, GETDATE());

-- Limpar alertas resolvidos com mais de 60 dias
-- DELETE FROM Alertas WHERE resolvido = 1 AND data_resolucao < DATEADD(day, -60, GETDATE());

-- Limpar métricas antigas (mais de 90 dias)
-- DELETE FROM MonitoramentoPerformance WHERE data_coleta < DATEADD(day, -90, GETDATE());

-- ========================================
-- VERIFICAÇÕES DE INTEGRIDADE
-- ========================================

-- Verificar produtos com estoque negativo (erro)
SELECT * FROM Produtos WHERE estoque_atual < 0;

-- Verificar lotes com quantidade negativa (erro)
SELECT * FROM Lotes WHERE quantidade_atual < 0;

-- Verificar produtos sem categoria
SELECT * FROM Produtos WHERE id_categoria IS NULL;

-- Verificar movimentações sem usuário
SELECT * FROM Movimentacoes WHERE id_usuario IS NULL;

-- ========================================
-- SQL AGENT JOBS - GERENCIAMENTO
-- ========================================

-- Listar todos os jobs
SELECT 
    job_id,
    name,
    enabled,
    date_created,
    date_modified
FROM msdb.dbo.sysjobs
WHERE name LIKE 'Job_%'
ORDER BY name;

-- Ver histórico de execução dos jobs
SELECT TOP 20
    j.name AS job_name,
    h.step_name,
    h.run_status,
    CASE h.run_status
        WHEN 0 THEN 'Falhou'
        WHEN 1 THEN 'Sucesso'
        WHEN 2 THEN 'Retry'
        WHEN 3 THEN 'Cancelado'
        WHEN 4 THEN 'Em execução'
    END AS status_descricao,
    h.run_date,
    h.run_time,
    h.message
FROM msdb.dbo.sysjobs j
INNER JOIN msdb.dbo.sysjobhistory h ON j.job_id = h.job_id
WHERE j.name LIKE 'Job_%'
ORDER BY h.run_date DESC, h.run_time DESC;

-- Habilitar/Desabilitar job
-- EXEC msdb.dbo.sp_update_job @job_name = 'Job_VerificarLotesVencendo', @enabled = 1; -- 1 = habilitar, 0 = desabilitar

-- Executar job manualmente
-- EXEC msdb.dbo.sp_start_job @job_name = 'Job_VerificarLotesVencendo';

-- ========================================
-- PERFORMANCE E OTIMIZAÇÃO
-- ========================================

-- Ver estatísticas de índices
SELECT 
    OBJECT_NAME(ips.object_id) AS TableName,
    i.name AS IndexName,
    ips.avg_fragmentation_in_percent,
    ips.page_count
FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') ips
INNER JOIN sys.indexes i ON ips.object_id = i.object_id AND ips.index_id = i.index_id
WHERE ips.avg_fragmentation_in_percent > 10
  AND ips.page_count > 100
ORDER BY ips.avg_fragmentation_in_percent DESC;

-- Atualizar estatísticas
-- EXEC sp_updatestats;

-- Rebuild de índices (executar durante baixa utilização)
-- ALTER INDEX ALL ON Produtos REBUILD;
-- ALTER INDEX ALL ON Lotes REBUILD;
-- ALTER INDEX ALL ON Movimentacoes REBUILD;

-- Ver tamanho das tabelas
SELECT 
    t.NAME AS TableName,
    p.rows AS RowCounts,
    SUM(a.total_pages) * 8 AS TotalSpaceKB,
    SUM(a.used_pages) * 8 AS UsedSpaceKB,
    (SUM(a.total_pages) - SUM(a.used_pages)) * 8 AS UnusedSpaceKB
FROM sys.tables t
INNER JOIN sys.indexes i ON t.OBJECT_ID = i.object_id
INNER JOIN sys.partitions p ON i.object_id = p.OBJECT_ID AND i.index_id = p.index_id
INNER JOIN sys.allocation_units a ON p.partition_id = a.container_id
WHERE t.is_ms_shipped = 0
GROUP BY t.Name, p.Rows
ORDER BY TotalSpaceKB DESC;

-- ========================================
-- BACKUP E RESTORE
-- ========================================

-- Criar backup do banco
-- BACKUP DATABASE EstoquePadaria 
-- TO DISK = 'C:\Backup\EstoquePadaria.bak' 
-- WITH INIT, COMPRESSION;

-- Verificar último backup
SELECT 
    database_name,
    backup_start_date,
    backup_finish_date,
    type,
    backup_size/1024/1024 AS backup_size_mb
FROM msdb.dbo.backupset
WHERE database_name = 'EstoquePadaria'
ORDER BY backup_start_date DESC;

-- Restaurar banco (CUIDADO!)
-- USE master;
-- ALTER DATABASE EstoquePadaria SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
-- RESTORE DATABASE EstoquePadaria 
-- FROM DISK = 'C:\Backup\EstoquePadaria.bak' 
-- WITH REPLACE;
-- ALTER DATABASE EstoquePadaria SET MULTI_USER;

-- ========================================
-- CONSULTAS ANALÍTICAS AVANÇADAS
-- ========================================

-- Tendência de consumo por produto (últimos 6 meses)
SELECT 
    p.nome_produto,
    DATEPART(YEAR, m.data_movimentacao) AS ano,
    DATEPART(MONTH, m.data_movimentacao) AS mes,
    SUM(m.quantidade) AS total_consumido
FROM Movimentacoes m
INNER JOIN Produtos p ON m.id_produto = p.id_produto
WHERE m.tipo_movimentacao = 'SAIDA'
  AND m.data_movimentacao >= DATEADD(MONTH, -6, GETDATE())
GROUP BY p.id_produto, p.nome_produto, DATEPART(YEAR, m.data_movimentacao), DATEPART(MONTH, m.data_movimentacao)
ORDER BY p.nome_produto, ano, mes;

-- Análise de fornecedores
SELECT 
    f.nome_fornecedor,
    COUNT(DISTINCT l.id_lote) AS total_lotes,
    SUM(l.quantidade_inicial) AS quantidade_total_fornecida,
    COUNT(CASE WHEN l.status = 'VENCIDO' THEN 1 END) AS lotes_vencidos,
    CAST(COUNT(CASE WHEN l.status = 'VENCIDO' THEN 1 END) * 100.0 / 
         COUNT(DISTINCT l.id_lote) AS DECIMAL(5,2)) AS percentual_vencidos,
    AVG(DATEDIFF(day, l.data_entrada, l.data_validade)) AS media_dias_validade
FROM Fornecedores f
LEFT JOIN Lotes l ON f.id_fornecedor = l.id_fornecedor
GROUP BY f.id_fornecedor, f.nome_fornecedor
ORDER BY total_lotes DESC;

-- Giro de estoque por categoria
SELECT 
    c.nome_categoria,
    AVG(p.estoque_atual) AS estoque_medio,
    (SELECT SUM(m.quantidade) 
     FROM Movimentacoes m
     INNER JOIN Produtos pr ON m.id_produto = pr.id_produto
     WHERE pr.id_categoria = c.id_categoria
       AND m.tipo_movimentacao = 'SAIDA'
       AND m.data_movimentacao >= DATEADD(day, -30, GETDATE())) AS consumo_30_dias,
    CASE 
        WHEN AVG(p.estoque_atual) > 0 THEN
            (SELECT SUM(m.quantidade) 
             FROM Movimentacoes m
             INNER JOIN Produtos pr ON m.id_produto = pr.id_produto
             WHERE pr.id_categoria = c.id_categoria
               AND m.tipo_movimentacao = 'SAIDA'
               AND m.data_movimentacao >= DATEADD(day, -30, GETDATE())) / AVG(p.estoque_atual)
        ELSE 0
    END AS giro_mensal
FROM Categorias c
INNER JOIN Produtos p ON c.id_categoria = p.id_categoria
WHERE p.ativo = 1
GROUP BY c.id_categoria, c.nome_categoria
ORDER BY giro_mensal DESC;

-- ========================================
-- USUÁRIOS E SEGURANÇA
-- ========================================

-- Listar usuários do sistema
SELECT 
    id_usuario,
    nome_usuario,
    login,
    email,
    tipo_usuario,
    ativo,
    data_criacao
FROM Usuarios
ORDER BY tipo_usuario, nome_usuario;

-- Atividade por usuário (últimos 30 dias)
SELECT 
    u.nome_usuario,
    u.tipo_usuario,
    COUNT(m.id_movimentacao) AS total_movimentacoes,
    COUNT(DISTINCT m.id_produto) AS produtos_diferentes,
    MIN(m.data_movimentacao) AS primeira_acao,
    MAX(m.data_movimentacao) AS ultima_acao
FROM Usuarios u
LEFT JOIN Movimentacoes m ON u.id_usuario = m.id_usuario
    AND m.data_movimentacao >= DATEADD(day, -30, GETDATE())
GROUP BY u.id_usuario, u.nome_usuario, u.tipo_usuario
ORDER BY total_movimentacoes DESC;

-- ========================================
-- EXPORTAÇÃO DE DADOS
-- ========================================

-- Exportar produtos para CSV (executar via BCP ou SSMS)
/*
bcp "SELECT * FROM EstoquePadaria.dbo.Produtos" queryout "produtos.csv" -S localhost -T -c -t","
*/

-- Exportar movimentações para CSV
/*
bcp "SELECT * FROM EstoquePadaria.dbo.vw_MovimentacoesRecentes" queryout "movimentacoes.csv" -S localhost -T -c -t","
*/

PRINT 'Comandos úteis carregados com sucesso!';
GO
