-- ========================================
-- SCRIPT DE EXEMPLO - USO DO SISTEMA
-- Execute após instalar o banco de dados
-- ========================================

USE EstoquePadaria;
GO

PRINT '========================================';
PRINT 'DEMONSTRAÇÃO DO SISTEMA DE ESTOQUE';
PRINT '========================================';
PRINT '';

-- ========================================
-- 1. VISUALIZAR DASHBOARD GERAL
-- ========================================
PRINT '1. DASHBOARD GERAL';
PRINT '----------------------------------------';
SELECT * FROM vw_DashboardGeral;
PRINT '';

-- ========================================
-- 2. REGISTRAR ENTRADA DE FARINHA
-- ========================================
PRINT '2. REGISTRANDO ENTRADA DE FARINHA DE TRIGO';
PRINT '----------------------------------------';
EXEC sp_RegistrarEntrada 
    @id_produto = 1,
    @numero_lote = 'LT-DEMO-001',
    @id_fornecedor = 1,
    @quantidade = 50.0,
    @data_validade = '2025-06-30',
    @preco_compra = 3.20,
    @id_usuario = 1,
    @observacao = 'Entrada de demonstração';
PRINT '';

-- ========================================
-- 3. VERIFICAR ESTOQUE ATUALIZADO
-- ========================================
PRINT '3. ESTOQUE ATUALIZADO DA FARINHA DE TRIGO';
PRINT '----------------------------------------';
SELECT 
    nome_produto,
    estoque_atual,
    estoque_minimo,
    estoque_maximo,
    sigla AS unidade
FROM Produtos p
INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
WHERE id_produto = 1;
PRINT '';

-- ========================================
-- 4. REGISTRAR SAÍDA (CONSUMO)
-- ========================================
PRINT '4. REGISTRANDO SAÍDA PARA PRODUÇÃO';
PRINT '----------------------------------------';
EXEC sp_RegistrarSaida 
    @id_produto = 1,
    @quantidade = 15.5,
    @id_usuario = 3,
    @motivo = 'Produção de 100 pães franceses';
PRINT '';

-- ========================================
-- 5. VERIFICAR PRODUTOS CRÍTICOS
-- ========================================
PRINT '5. PRODUTOS COM ESTOQUE CRÍTICO';
PRINT '----------------------------------------';
SELECT TOP 5
    nome_produto,
    nome_categoria,
    estoque_atual,
    estoque_minimo,
    unidade,
    nivel_criticidade,
    percentual_estoque
FROM vw_ProdutosCriticos
ORDER BY percentual_estoque ASC;
PRINT '';

-- ========================================
-- 6. VERIFICAR PRODUTOS VENCENDO
-- ========================================
PRINT '6. PRODUTOS VENCENDO NOS PRÓXIMOS 30 DIAS';
PRINT '----------------------------------------';
SELECT TOP 5
    nome_produto,
    numero_lote,
    quantidade_atual,
    unidade,
    data_validade,
    dias_ate_vencimento,
    prioridade
FROM vw_ProdutosVencendo
ORDER BY dias_ate_vencimento ASC;
PRINT '';

-- ========================================
-- 7. TOP PRODUTOS CONSUMIDOS
-- ========================================
PRINT '7. TOP 5 PRODUTOS MAIS CONSUMIDOS';
PRINT '----------------------------------------';
SELECT TOP 5
    nome_produto,
    nome_categoria,
    quantidade_consumida,
    unidade,
    numero_saidas,
    status_estoque
FROM vw_TopProdutosConsumidos
ORDER BY quantidade_consumida DESC;
PRINT '';

-- ========================================
-- 8. ALERTAS ATIVOS NO SISTEMA
-- ========================================
PRINT '8. ALERTAS ATIVOS (NÃO RESOLVIDOS)';
PRINT '----------------------------------------';
SELECT TOP 10
    tipo_alerta,
    nivel_criticidade,
    mensagem,
    nome_produto,
    DATEDIFF(hour, data_alerta, GETDATE()) AS horas_desde_alerta
FROM vw_AlertasAtivos
ORDER BY ordem_prioridade ASC, horas_desde_alerta DESC;
PRINT '';

-- ========================================
-- 9. ANÁLISE DE DESPERDÍCIO
-- ========================================
PRINT '9. ANÁLISE DE DESPERDÍCIO (ÚLTIMOS 3 MESES)';
PRINT '----------------------------------------';
SELECT TOP 5
    nome_produto,
    nome_categoria,
    quantidade_descartada,
    unidade,
    valor_desperdicado,
    numero_descartes,
    percentual_desperdicio
FROM vw_AnaliseDesperdicio
ORDER BY valor_desperdicado DESC;
PRINT '';

-- ========================================
-- 10. PERFORMANCE POR CATEGORIA
-- ========================================
PRINT '10. ANÁLISE POR CATEGORIA';
PRINT '----------------------------------------';
SELECT 
    nome_categoria,
    total_produtos,
    valor_total_estoque,
    produtos_estoque_baixo,
    lotes_ativos,
    consumo_30_dias
FROM vw_PerformanceCategoria
ORDER BY valor_total_estoque DESC;
PRINT '';

-- ========================================
-- 11. MOVIMENTAÇÕES RECENTES
-- ========================================
PRINT '11. ÚLTIMAS 10 MOVIMENTAÇÕES';
PRINT '----------------------------------------';
SELECT TOP 10
    tipo_movimentacao,
    nome_produto,
    quantidade,
    unidade,
    nome_usuario,
    data_movimentacao,
    motivo
FROM vw_MovimentacoesRecentes
ORDER BY data_movimentacao DESC;
PRINT '';

-- ========================================
-- 12. LOG DE AUDITORIA
-- ========================================
PRINT '12. ÚLTIMAS AÇÕES DE AUDITORIA';
PRINT '----------------------------------------';
SELECT TOP 10
    tabela_afetada,
    tipo_operacao,
    nome_usuario,
    data_operacao,
    minutos_atras
FROM vw_LogAuditoriaRecente
ORDER BY data_operacao DESC;
PRINT '';

-- ========================================
-- 13. CONSULTA COMPLEXA - ANÁLISE COMPLETA
-- ========================================
PRINT '13. ANÁLISE COMPLETA DE ESTOQUE';
PRINT '----------------------------------------';
SELECT 
    c.nome_categoria,
    COUNT(DISTINCT p.id_produto) AS total_produtos,
    SUM(p.estoque_atual) AS estoque_total,
    AVG(p.preco_unitario) AS preco_medio,
    MIN(p.estoque_atual) AS estoque_minimo_categoria,
    MAX(p.estoque_atual) AS estoque_maximo_categoria,
    SUM(p.estoque_atual * p.preco_unitario) AS valor_total,
    (SELECT COUNT(*) FROM Lotes l 
     INNER JOIN Produtos pr ON l.id_produto = pr.id_produto 
     WHERE pr.id_categoria = c.id_categoria 
       AND l.status = 'ATIVO') AS lotes_ativos
FROM Categorias c
INNER JOIN Produtos p ON c.id_categoria = p.id_categoria
WHERE p.ativo = 1
GROUP BY c.id_categoria, c.nome_categoria
ORDER BY valor_total DESC;
PRINT '';

-- ========================================
-- 14. VERIFICAR INTEGRIDADE DOS DADOS
-- ========================================
PRINT '14. VERIFICAÇÃO DE INTEGRIDADE';
PRINT '----------------------------------------';
SELECT 
    COUNT(*) AS total_produtos,
    SUM(CASE WHEN estoque_atual < 0 THEN 1 ELSE 0 END) AS produtos_estoque_negativo,
    SUM(CASE WHEN estoque_atual > estoque_maximo THEN 1 ELSE 0 END) AS produtos_acima_maximo,
    SUM(CASE WHEN preco_unitario <= 0 THEN 1 ELSE 0 END) AS produtos_preco_invalido
FROM Produtos;
PRINT '';

-- ========================================
-- 15. SIMULAR ALERTAS DE TESTE
-- ========================================
PRINT '15. SIMULANDO ALERTAS (REDUZINDO ESTOQUE)';
PRINT '----------------------------------------';

-- Simular consumo alto para gerar alerta
DECLARE @id_teste INT = 8; -- Açúcar Refinado

-- Verificar estoque antes
SELECT 'ANTES:' AS Status, estoque_atual, estoque_minimo 
FROM Produtos WHERE id_produto = @id_teste;

-- Registrar saída grande
EXEC sp_RegistrarSaida 
    @id_produto = @id_teste,
    @quantidade = 100.0,
    @id_usuario = 3,
    @motivo = 'Teste de alerta - grande consumo';

-- Verificar estoque depois
SELECT 'DEPOIS:' AS Status, estoque_atual, estoque_minimo 
FROM Produtos WHERE id_produto = @id_teste;

-- Verificar se gerou alerta
SELECT TOP 3 
    tipo_alerta,
    nivel_criticidade,
    mensagem,
    data_alerta
FROM Alertas 
WHERE id_produto = @id_teste
ORDER BY data_alerta DESC;
PRINT '';

-- ========================================
-- 16. ESTATÍSTICAS DO BANCO
-- ========================================
PRINT '16. ESTATÍSTICAS DO BANCO DE DADOS';
PRINT '----------------------------------------';
SELECT 
    'Produtos' AS Tabela, COUNT(*) AS Total FROM Produtos
UNION ALL
SELECT 'Lotes', COUNT(*) FROM Lotes
UNION ALL
SELECT 'Movimentações', COUNT(*) FROM Movimentacoes
UNION ALL
SELECT 'Alertas', COUNT(*) FROM Alertas
UNION ALL
SELECT 'Usuários', COUNT(*) FROM Usuarios
UNION ALL
SELECT 'Fornecedores', COUNT(*) FROM Fornecedores
UNION ALL
SELECT 'Categorias', COUNT(*) FROM Categorias
ORDER BY Total DESC;
PRINT '';

-- ========================================
-- 17. PERFORMANCE DO SISTEMA
-- ========================================
PRINT '17. MÉTRICAS DE PERFORMANCE';
PRINT '----------------------------------------';
EXEC sp_MonitorarPerformance;

SELECT TOP 5
    tipo_metrica,
    valor_metrica,
    descricao,
    data_coleta
FROM vw_MetricsPerformance
WHERE ordem = 1
ORDER BY data_coleta DESC;
PRINT '';

PRINT '========================================';
PRINT 'DEMONSTRAÇÃO CONCLUÍDA!';
PRINT '';
PRINT 'Próximos passos:';
PRINT '1. Configure os SQL Agent Jobs (script 08)';
PRINT '2. Configure o Python para alertas (estoque_monitor.py)';
PRINT '3. Conecte ao Power BI ou Grafana para dashboards';
PRINT '4. Execute os relatórios conforme necessidade';
PRINT '========================================';
GO
