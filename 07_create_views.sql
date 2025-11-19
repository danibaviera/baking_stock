-- ========================================
-- VIEWS PARA DASHBOARD E RELATÓRIOS
-- ========================================

USE EstoquePadaria;
GO

-- View: Dashboard Principal - Visão Geral
CREATE VIEW vw_DashboardGeral AS
SELECT 
    (SELECT COUNT(*) FROM Produtos WHERE ativo = 1) AS total_produtos_ativos,
    (SELECT COUNT(*) FROM Produtos WHERE estoque_atual <= estoque_minimo AND ativo = 1) AS produtos_estoque_baixo,
    (SELECT COUNT(*) FROM Produtos WHERE estoque_atual = 0 AND ativo = 1) AS produtos_sem_estoque,
    (SELECT COUNT(*) FROM Lotes WHERE status = 'ATIVO' AND quantidade_atual > 0) AS lotes_ativos,
    (SELECT COUNT(*) FROM Lotes WHERE DATEDIFF(day, GETDATE(), data_validade) <= 7 
            AND quantidade_atual > 0 AND status = 'ATIVO') AS lotes_vencendo,
    (SELECT COUNT(*) FROM Lotes WHERE status = 'VENCIDO' AND quantidade_atual > 0) AS lotes_vencidos,
    (SELECT COUNT(*) FROM Alertas WHERE resolvido = 0) AS alertas_pendentes,
    (SELECT SUM(estoque_atual * preco_unitario) FROM Produtos WHERE ativo = 1) AS valor_total_estoque,
    (SELECT COUNT(*) FROM Movimentacoes WHERE 
            CAST(data_movimentacao AS DATE) = CAST(GETDATE() AS DATE)) AS movimentacoes_hoje;
GO

-- View: Produtos Críticos
CREATE VIEW vw_ProdutosCriticos AS
SELECT 
    p.id_produto,
    p.nome_produto,
    c.nome_categoria,
    p.estoque_atual,
    p.estoque_minimo,
    u.sigla AS unidade,
    CAST(((p.estoque_atual / NULLIF(p.estoque_minimo, 0)) * 100) AS DECIMAL(5,2)) AS percentual_estoque,
    CASE 
        WHEN p.estoque_atual = 0 THEN 'ZERADO'
        WHEN p.estoque_atual <= (p.estoque_minimo * 0.5) THEN 'CRÍTICO'
        WHEN p.estoque_atual <= p.estoque_minimo THEN 'BAIXO'
    END AS nivel_criticidade,
    (SELECT TOP 1 data_movimentacao 
     FROM Movimentacoes 
     WHERE id_produto = p.id_produto 
     ORDER BY data_movimentacao DESC) AS ultima_movimentacao
FROM Produtos p
INNER JOIN Categorias c ON p.id_categoria = c.id_categoria
INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
WHERE p.estoque_atual <= p.estoque_minimo AND p.ativo = 1;
GO

-- View: Produtos Vencendo
CREATE VIEW vw_ProdutosVencendo AS
SELECT 
    l.id_lote,
    l.numero_lote,
    p.id_produto,
    p.nome_produto,
    c.nome_categoria,
    l.quantidade_atual,
    u.sigla AS unidade,
    l.data_validade,
    DATEDIFF(day, GETDATE(), l.data_validade) AS dias_ate_vencimento,
    f.nome_fornecedor,
    (l.quantidade_atual * p.preco_unitario) AS valor_risco,
    CASE 
        WHEN DATEDIFF(day, GETDATE(), l.data_validade) <= 0 THEN 'VENCIDO'
        WHEN DATEDIFF(day, GETDATE(), l.data_validade) <= 3 THEN 'URGENTE'
        WHEN DATEDIFF(day, GETDATE(), l.data_validade) <= 7 THEN 'ATENÇÃO'
        ELSE 'MONITORAR'
    END AS prioridade
FROM Lotes l
INNER JOIN Produtos p ON l.id_produto = p.id_produto
INNER JOIN Categorias c ON p.id_categoria = c.id_categoria
INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
INNER JOIN Fornecedores f ON l.id_fornecedor = f.id_fornecedor
WHERE DATEDIFF(day, GETDATE(), l.data_validade) <= 30
  AND l.quantidade_atual > 0
  AND l.status IN ('ATIVO', 'VENCIDO');
GO

-- View: Top Produtos Mais Consumidos (últimos 30 dias)
CREATE VIEW vw_TopProdutosConsumidos AS
SELECT TOP 20
    p.id_produto,
    p.nome_produto,
    c.nome_categoria,
    SUM(m.quantidade) AS quantidade_consumida,
    u.sigla AS unidade,
    COUNT(m.id_movimentacao) AS numero_saidas,
    SUM(m.quantidade * p.preco_unitario) AS valor_total_consumido,
    AVG(m.quantidade) AS media_por_saida,
    p.estoque_atual,
    CASE 
        WHEN p.estoque_atual <= p.estoque_minimo THEN 'REABASTECER'
        ELSE 'OK'
    END AS status_estoque
FROM Movimentacoes m
INNER JOIN Produtos p ON m.id_produto = p.id_produto
INNER JOIN Categorias c ON p.id_categoria = c.id_categoria
INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
WHERE m.tipo_movimentacao = 'SAIDA'
  AND m.data_movimentacao >= DATEADD(day, -30, GETDATE())
GROUP BY p.id_produto, p.nome_produto, c.nome_categoria, u.sigla, p.estoque_atual, p.estoque_minimo;
GO

-- View: Análise de Desperdício
CREATE VIEW vw_AnaliseDesperdicio AS
SELECT 
    p.id_produto,
    p.nome_produto,
    c.nome_categoria,
    SUM(m.quantidade) AS quantidade_descartada,
    u.sigla AS unidade,
    SUM(m.quantidade * p.preco_unitario) AS valor_desperdicado,
    COUNT(m.id_movimentacao) AS numero_descartes,
    MIN(m.data_movimentacao) AS primeiro_descarte,
    MAX(m.data_movimentacao) AS ultimo_descarte,
    (SELECT SUM(quantidade) FROM Movimentacoes 
     WHERE id_produto = p.id_produto AND tipo_movimentacao = 'ENTRADA' 
     AND data_movimentacao >= DATEADD(month, -3, GETDATE())) AS total_entrada_trimestre,
    CAST((SUM(m.quantidade) / 
          NULLIF((SELECT SUM(quantidade) FROM Movimentacoes 
                  WHERE id_produto = p.id_produto AND tipo_movimentacao = 'ENTRADA' 
                  AND data_movimentacao >= DATEADD(month, -3, GETDATE())), 0) * 100) 
         AS DECIMAL(5,2)) AS percentual_desperdicio
FROM Movimentacoes m
INNER JOIN Produtos p ON m.id_produto = p.id_produto
INNER JOIN Categorias c ON p.id_categoria = c.id_categoria
INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
WHERE m.tipo_movimentacao = 'DESCARTE'
  AND m.data_movimentacao >= DATEADD(month, -3, GETDATE())
GROUP BY p.id_produto, p.nome_produto, c.nome_categoria, u.sigla;
GO

-- View: Histórico de Movimentações Recentes
CREATE VIEW vw_MovimentacoesRecentes AS
SELECT TOP 100
    m.id_movimentacao,
    m.tipo_movimentacao,
    p.nome_produto,
    c.nome_categoria,
    m.quantidade,
    u.sigla AS unidade,
    m.data_movimentacao,
    us.nome_usuario,
    us.tipo_usuario,
    m.motivo,
    l.numero_lote,
    (m.quantidade * p.preco_unitario) AS valor_movimentacao
FROM Movimentacoes m
INNER JOIN Produtos p ON m.id_produto = p.id_produto
INNER JOIN Categorias c ON p.id_categoria = c.id_categoria
INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
INNER JOIN Usuarios us ON m.id_usuario = us.id_usuario
LEFT JOIN Lotes l ON m.id_lote = l.id_lote
ORDER BY m.data_movimentacao DESC;
GO

-- View: Alertas Ativos
CREATE VIEW vw_AlertasAtivos AS
SELECT 
    a.id_alerta,
    a.tipo_alerta,
    a.nivel_criticidade,
    a.mensagem,
    a.data_alerta,
    p.nome_produto,
    c.nome_categoria,
    l.numero_lote,
    DATEDIFF(hour, a.data_alerta, GETDATE()) AS horas_desde_alerta,
    CASE a.nivel_criticidade
        WHEN 'CRITICO' THEN 1
        WHEN 'ALTO' THEN 2
        WHEN 'MEDIO' THEN 3
        ELSE 4
    END AS ordem_prioridade
FROM Alertas a
LEFT JOIN Produtos p ON a.id_produto = p.id_produto
LEFT JOIN Categorias c ON p.id_categoria = c.id_categoria
LEFT JOIN Lotes l ON a.id_lote = l.id_lote
WHERE a.resolvido = 0;
GO

-- View: Performance por Categoria
CREATE VIEW vw_PerformanceCategoria AS
SELECT 
    c.nome_categoria,
    COUNT(DISTINCT p.id_produto) AS total_produtos,
    SUM(p.estoque_atual) AS estoque_total,
    SUM(p.estoque_atual * p.preco_unitario) AS valor_total_estoque,
    AVG(p.preco_unitario) AS preco_medio,
    SUM(CASE WHEN p.estoque_atual <= p.estoque_minimo THEN 1 ELSE 0 END) AS produtos_estoque_baixo,
    (SELECT COUNT(*) FROM Lotes l 
     INNER JOIN Produtos pr ON l.id_produto = pr.id_produto 
     WHERE pr.id_categoria = c.id_categoria 
       AND l.status = 'ATIVO' 
       AND l.quantidade_atual > 0) AS lotes_ativos,
    (SELECT SUM(m.quantidade) FROM Movimentacoes m
     INNER JOIN Produtos pr ON m.id_produto = pr.id_produto
     WHERE pr.id_categoria = c.id_categoria 
       AND m.tipo_movimentacao = 'SAIDA'
       AND m.data_movimentacao >= DATEADD(day, -30, GETDATE())) AS consumo_30_dias
FROM Categorias c
INNER JOIN Produtos p ON c.id_categoria = p.id_categoria
WHERE p.ativo = 1
GROUP BY c.id_categoria, c.nome_categoria;
GO

-- View: Fornecedores - Análise de Qualidade
CREATE VIEW vw_AnaliseQualidadeFornecedores AS
SELECT 
    f.id_fornecedor,
    f.nome_fornecedor,
    f.telefone,
    f.email,
    COUNT(DISTINCT l.id_lote) AS total_lotes_fornecidos,
    SUM(l.quantidade_inicial) AS quantidade_total_fornecida,
    COUNT(DISTINCT CASE WHEN l.status = 'VENCIDO' THEN l.id_lote END) AS lotes_vencidos,
    SUM(CASE WHEN l.status = 'DESCARTADO' THEN l.quantidade_inicial ELSE 0 END) AS quantidade_descartada,
    CAST((COUNT(DISTINCT CASE WHEN l.status = 'VENCIDO' THEN l.id_lote END) * 100.0 / 
          NULLIF(COUNT(DISTINCT l.id_lote), 0)) AS DECIMAL(5,2)) AS percentual_lotes_vencidos,
    AVG(DATEDIFF(day, l.data_entrada, l.data_validade)) AS media_dias_validade,
    MAX(l.data_entrada) AS ultima_entrega
FROM Fornecedores f
LEFT JOIN Lotes l ON f.id_fornecedor = l.id_fornecedor
WHERE f.ativo = 1
GROUP BY f.id_fornecedor, f.nome_fornecedor, f.telefone, f.email;
GO

-- View: Log de Auditoria Recente
CREATE VIEW vw_LogAuditoriaRecente AS
SELECT TOP 200
    la.id_log,
    la.tabela_afetada,
    la.tipo_operacao,
    la.registro_id,
    u.nome_usuario,
    u.tipo_usuario,
    la.data_operacao,
    la.ip_usuario,
    DATEDIFF(minute, la.data_operacao, GETDATE()) AS minutos_atras
FROM LogAuditoria la
INNER JOIN Usuarios u ON la.id_usuario = u.id_usuario
ORDER BY la.data_operacao DESC;
GO

-- View: Métricas de Performance
CREATE VIEW vw_MetricsPerformance AS
SELECT 
    tipo_metrica,
    valor_metrica,
    descricao,
    data_coleta,
    ROW_NUMBER() OVER (PARTITION BY tipo_metrica ORDER BY data_coleta DESC) AS ordem
FROM MonitoramentoPerformance;
GO

PRINT 'Views criadas com sucesso!';
GO
