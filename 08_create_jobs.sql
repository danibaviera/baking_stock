-- ========================================
-- SQL SERVER AGENT JOBS
-- Jobs para automação e monitoramento
-- ========================================

USE EstoquePadaria;
GO

/*
NOTA: Para criar SQL Server Agent Jobs, você precisa:
1. SQL Server Agent deve estar rodando
2. Permissões adequadas (sysadmin ou SQLAgentUserRole)
3. Executar via Management Studio ou sp_add_job

Os scripts abaixo criam os Jobs necessários.
*/

-- ========================================
-- JOB 1: Verificar Lotes Vencendo
-- Executa: A cada 6 horas
-- ========================================

USE msdb;
GO

-- Deletar job se já existir
IF EXISTS (SELECT 1 FROM msdb.dbo.sysjobs WHERE name = 'Job_VerificarLotesVencendo')
BEGIN
    EXEC msdb.dbo.sp_delete_job @job_name = 'Job_VerificarLotesVencendo';
END
GO

-- Criar o Job
EXEC msdb.dbo.sp_add_job
    @job_name = N'Job_VerificarLotesVencendo',
    @enabled = 1,
    @description = N'Verifica lotes que estão vencendo e gera alertas',
    @category_name = N'Database Maintenance';
GO

-- Adicionar step ao Job
EXEC msdb.dbo.sp_add_jobstep
    @job_name = N'Job_VerificarLotesVencendo',
    @step_name = N'Verificar e Atualizar Lotes Vencidos',
    @subsystem = N'TSQL',
    @command = N'
USE EstoquePadaria;

-- Atualizar status de lotes vencidos
UPDATE Lotes
SET status = ''VENCIDO''
WHERE data_validade < CAST(GETDATE() AS DATE)
  AND status = ''ATIVO''
  AND quantidade_atual > 0;

-- Gerar alertas para lotes vencidos recentemente
INSERT INTO Alertas (id_produto, id_lote, tipo_alerta, mensagem, nivel_criticidade)
SELECT 
    l.id_produto,
    l.id_lote,
    ''PRODUTO_VENCIDO'',
    ''URGENTE! Lote '' + l.numero_lote + '' do produto '' + p.nome_produto + '' venceu em '' + 
    CONVERT(VARCHAR, l.data_validade, 103) + ''. Quantidade: '' + CAST(l.quantidade_atual AS VARCHAR) + '' '' + u.sigla,
    ''CRITICO''
FROM Lotes l
INNER JOIN Produtos p ON l.id_produto = p.id_produto
INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
WHERE l.data_validade < CAST(GETDATE() AS DATE)
  AND l.quantidade_atual > 0
  AND l.status = ''VENCIDO''
  AND NOT EXISTS (
      SELECT 1 FROM Alertas a 
      WHERE a.id_lote = l.id_lote 
        AND a.tipo_alerta = ''PRODUTO_VENCIDO''
        AND a.resolvido = 0
  );

-- Gerar alertas para lotes vencendo nos próximos 7 dias
INSERT INTO Alertas (id_produto, id_lote, tipo_alerta, mensagem, nivel_criticidade)
SELECT 
    l.id_produto,
    l.id_lote,
    ''PRODUTO_VENCENDO'',
    ''Lote '' + l.numero_lote + '' do produto '' + p.nome_produto + 
    '' vence em '' + CAST(DATEDIFF(day, GETDATE(), l.data_validade) AS VARCHAR) + '' dias. '' +
    ''Quantidade: '' + CAST(l.quantidade_atual AS VARCHAR) + '' '' + u.sigla,
    CASE 
        WHEN DATEDIFF(day, GETDATE(), l.data_validade) <= 3 THEN ''ALTO''
        ELSE ''MEDIO''
    END
FROM Lotes l
INNER JOIN Produtos p ON l.id_produto = p.id_produto
INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
WHERE DATEDIFF(day, GETDATE(), l.data_validade) BETWEEN 1 AND 7
  AND l.quantidade_atual > 0
  AND l.status = ''ATIVO''
  AND NOT EXISTS (
      SELECT 1 FROM Alertas a 
      WHERE a.id_lote = l.id_lote 
        AND a.tipo_alerta IN (''PRODUTO_VENCENDO'', ''PRODUTO_VENCIDO'')
        AND a.resolvido = 0
  );
',
    @database_name = N'EstoquePadaria',
    @on_success_action = 1,
    @on_fail_action = 2;
GO

-- Criar schedule (a cada 6 horas)
EXEC msdb.dbo.sp_add_schedule
    @schedule_name = N'Schedule_A_Cada_6_Horas',
    @freq_type = 4, -- Daily
    @freq_interval = 1,
    @freq_subday_type = 8, -- Hours
    @freq_subday_interval = 6,
    @active_start_time = 60000; -- 06:00:00
GO

-- Associar schedule ao job
EXEC msdb.dbo.sp_attach_schedule
    @job_name = N'Job_VerificarLotesVencendo',
    @schedule_name = N'Schedule_A_Cada_6_Horas';
GO

-- Adicionar servidor local
EXEC msdb.dbo.sp_add_jobserver
    @job_name = N'Job_VerificarLotesVencendo',
    @server_name = N'(local)';
GO

-- ========================================
-- JOB 2: Monitorar Estoque Baixo
-- Executa: A cada 4 horas
-- ========================================

IF EXISTS (SELECT 1 FROM msdb.dbo.sysjobs WHERE name = 'Job_MonitorarEstoqueBaixo')
BEGIN
    EXEC msdb.dbo.sp_delete_job @job_name = 'Job_MonitorarEstoqueBaixo';
END
GO

EXEC msdb.dbo.sp_add_job
    @job_name = N'Job_MonitorarEstoqueBaixo',
    @enabled = 1,
    @description = N'Monitora produtos com estoque baixo e gera alertas',
    @category_name = N'Database Maintenance';
GO

EXEC msdb.dbo.sp_add_jobstep
    @job_name = N'Job_MonitorarEstoqueBaixo',
    @step_name = N'Verificar Estoques',
    @subsystem = N'TSQL',
    @command = N'
USE EstoquePadaria;

-- Resolver alertas de produtos que foram reabastecidos
UPDATE Alertas
SET resolvido = 1, data_resolucao = GETDATE()
WHERE tipo_alerta IN (''ESTOQUE_BAIXO'', ''ESTOQUE_CRITICO'', ''ESTOQUE_ZERADO'')
  AND resolvido = 0
  AND id_produto IN (
      SELECT id_produto FROM Produtos 
      WHERE estoque_atual > estoque_minimo
  );

-- Os novos alertas serão gerados automaticamente pelo trigger trg_AlertaEstoqueBaixo
-- quando houver atualizações de estoque

-- Gerar relatório de produtos críticos (apenas para log)
DECLARE @produtos_criticos INT;
SELECT @produtos_criticos = COUNT(*) 
FROM Produtos 
WHERE estoque_atual <= estoque_minimo AND ativo = 1;

IF @produtos_criticos > 0
BEGIN
    PRINT ''ALERTA: '' + CAST(@produtos_criticos AS VARCHAR) + '' produtos com estoque baixo!'';
END
',
    @database_name = N'EstoquePadaria',
    @on_success_action = 1,
    @on_fail_action = 2;
GO

EXEC msdb.dbo.sp_add_schedule
    @schedule_name = N'Schedule_A_Cada_4_Horas',
    @freq_type = 4,
    @freq_interval = 1,
    @freq_subday_type = 8,
    @freq_subday_interval = 4,
    @active_start_time = 70000;
GO

EXEC msdb.dbo.sp_attach_schedule
    @job_name = N'Job_MonitorarEstoqueBaixo',
    @schedule_name = N'Schedule_A_Cada_4_Horas';
GO

EXEC msdb.dbo.sp_add_jobserver
    @job_name = N'Job_MonitorarEstoqueBaixo',
    @server_name = N'(local)';
GO

-- ========================================
-- JOB 3: Coletar Métricas de Performance
-- Executa: Diariamente às 23:00
-- ========================================

IF EXISTS (SELECT 1 FROM msdb.dbo.sysjobs WHERE name = 'Job_ColetarMetricsPerformance')
BEGIN
    EXEC msdb.dbo.sp_delete_job @job_name = 'Job_ColetarMetricsPerformance';
END
GO

EXEC msdb.dbo.sp_add_job
    @job_name = N'Job_ColetarMetricsPerformance',
    @enabled = 1,
    @description = N'Coleta métricas de performance do banco de dados',
    @category_name = N'Database Maintenance';
GO

EXEC msdb.dbo.sp_add_jobstep
    @job_name = N'Job_ColetarMetricsPerformance',
    @step_name = N'Executar Procedure de Monitoramento',
    @subsystem = N'TSQL',
    @command = N'
USE EstoquePadaria;
EXEC sp_MonitorarPerformance;

-- Limpar dados antigos (manter últimos 90 dias)
DELETE FROM MonitoramentoPerformance
WHERE data_coleta < DATEADD(day, -90, GETDATE());

-- Limpar logs de auditoria antigos (manter últimos 180 dias)
DELETE FROM LogAuditoria
WHERE data_operacao < DATEADD(day, -180, GETDATE());

-- Limpar alertas resolvidos antigos (manter últimos 60 dias)
DELETE FROM Alertas
WHERE resolvido = 1 
  AND data_resolucao < DATEADD(day, -60, GETDATE());
',
    @database_name = N'EstoquePadaria',
    @on_success_action = 1,
    @on_fail_action = 2;
GO

EXEC msdb.dbo.sp_add_schedule
    @schedule_name = N'Schedule_Diario_23h',
    @freq_type = 4,
    @freq_interval = 1,
    @active_start_time = 230000;
GO

EXEC msdb.dbo.sp_attach_schedule
    @job_name = N'Job_ColetarMetricsPerformance',
    @schedule_name = N'Schedule_Diario_23h';
GO

EXEC msdb.dbo.sp_add_jobserver
    @job_name = N'Job_ColetarMetricsPerformance',
    @server_name = N'(local)';
GO

-- ========================================
-- JOB 4: Backup e Manutenção
-- Executa: Diariamente às 02:00
-- ========================================

IF EXISTS (SELECT 1 FROM msdb.dbo.sysjobs WHERE name = 'Job_BackupManutencao')
BEGIN
    EXEC msdb.dbo.sp_delete_job @job_name = 'Job_BackupManutencao';
END
GO

EXEC msdb.dbo.sp_add_job
    @job_name = N'Job_BackupManutencao',
    @enabled = 1,
    @description = N'Realiza backup e manutenção do banco de dados',
    @category_name = N'Database Maintenance';
GO

EXEC msdb.dbo.sp_add_jobstep
    @job_name = N'Job_BackupManutencao',
    @step_name = N'Executar Backup e Rebuild Index',
    @subsystem = N'TSQL',
    @command = N'
USE EstoquePadaria;

-- Atualizar estatísticas
EXEC sp_updatestats;

-- Rebuild de índices fragmentados
DECLARE @TableName VARCHAR(255);
DECLARE @sql NVARCHAR(1000);

DECLARE index_cursor CURSOR FOR
SELECT DISTINCT OBJECT_NAME(object_id)
FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, ''LIMITED'')
WHERE avg_fragmentation_in_percent > 30
  AND index_id > 0;

OPEN index_cursor;
FETCH NEXT FROM index_cursor INTO @TableName;

WHILE @@FETCH_STATUS = 0
BEGIN
    SET @sql = ''ALTER INDEX ALL ON ['' + @TableName + ''] REBUILD'';
    EXEC sp_executesql @sql;
    FETCH NEXT FROM index_cursor INTO @TableName;
END

CLOSE index_cursor;
DEALLOCATE index_cursor;

-- Backup do banco de dados (ajustar caminho conforme necessário)
-- BACKUP DATABASE EstoquePadaria TO DISK = ''C:\Backup\EstoquePadaria.bak'' WITH INIT;
',
    @database_name = N'EstoquePadaria',
    @on_success_action = 1,
    @on_fail_action = 2;
GO

EXEC msdb.dbo.sp_add_schedule
    @schedule_name = N'Schedule_Diario_02h',
    @freq_type = 4,
    @freq_interval = 1,
    @active_start_time = 20000;
GO

EXEC msdb.dbo.sp_attach_schedule
    @job_name = N'Job_BackupManutencao',
    @schedule_name = N'Schedule_Diario_02h';
GO

EXEC msdb.dbo.sp_add_jobserver
    @job_name = N'Job_BackupManutencao',
    @server_name = N'(local)';
GO

PRINT 'SQL Agent Jobs criados com sucesso!';
PRINT 'Jobs configurados:';
PRINT '1. Job_VerificarLotesVencendo - A cada 6 horas';
PRINT '2. Job_MonitorarEstoqueBaixo - A cada 4 horas';
PRINT '3. Job_ColetarMetricsPerformance - Diariamente às 23:00';
PRINT '4. Job_BackupManutencao - Diariamente às 02:00';
PRINT '';
PRINT 'IMPORTANTE: Certifique-se de que o SQL Server Agent está rodando!';
GO
