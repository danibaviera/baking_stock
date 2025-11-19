-- ========================================
-- INSERÇÃO DE DADOS INICIAIS
-- ========================================

USE EstoquePadaria;
GO

-- Inserir Categorias
INSERT INTO Categorias (nome_categoria, descricao) VALUES
('FARINHAS', 'Diferentes tipos de farinhas para panificação'),
('AÇÚCARES', 'Açúcares e adoçantes'),
('GORDURAS', 'Manteigas, margarinas e óleos'),
('OVOS E LATICÍNIOS', 'Ovos, leite e derivados'),
('FERMENTOS', 'Fermentos biológicos e químicos'),
('CONDIMENTOS', 'Sal, especiarias e condimentos'),
('FRUTAS E RECHEIOS', 'Frutas secas, geleias e recheios'),
('CHOCOLATES', 'Chocolates e cacau'),
('ESSÊNCIAS', 'Essências e aromatizantes');
GO

-- Inserir Unidades de Medida
INSERT INTO UnidadesMedida (sigla, descricao) VALUES
('KG', 'Quilograma'),
('G', 'Grama'),
('L', 'Litro'),
('ML', 'Mililitro'),
('UN', 'Unidade'),
('DZ', 'Dúzia'),
('CX', 'Caixa'),
('PCT', 'Pacote');
GO

-- Inserir Fornecedores
INSERT INTO Fornecedores (nome_fornecedor, cnpj, telefone, email, endereco) VALUES
('Moinho São José', '12.345.678/0001-90', '(11) 3456-7890', 'contato@moinhosjose.com.br', 'Rua das Farinhas, 100, São Paulo'),
('Distribuidora Doce Sabor', '23.456.789/0001-91', '(11) 3567-8901', 'vendas@docesabor.com.br', 'Av. Açucareira, 200, São Paulo'),
('Laticínios Bom Leite', '34.567.890/0001-92', '(11) 3678-9012', 'pedidos@bomleite.com.br', 'Rua do Leite, 300, São Paulo'),
('Ovos Caipira Ltda', '45.678.901/0001-93', '(11) 3789-0123', 'contato@ovoscaipira.com.br', 'Sítio Ovo Feliz, KM 45, Interior SP'),
('Chocolateria Belga', '56.789.012/0001-94', '(11) 3890-1234', 'vendas@chocolateriabelga.com.br', 'Rua Cacau, 500, São Paulo');
GO

-- Inserir Produtos
INSERT INTO Produtos (nome_produto, id_categoria, id_unidade, estoque_minimo, estoque_atual, estoque_maximo, preco_unitario, dias_validade) VALUES
-- FARINHAS
('Farinha de Trigo Tipo 1', 1, 1, 50, 150, 500, 3.50, 180),
('Farinha de Trigo Integral', 1, 1, 20, 80, 200, 4.20, 120),
('Farinha de Centeio', 1, 1, 10, 40, 100, 6.50, 120),
('Farinha de Aveia', 1, 1, 15, 50, 150, 5.80, 90),
('Farinha de Milho', 1, 1, 10, 35, 100, 3.80, 180),
('Farinha de Arroz', 1, 1, 8, 25, 80, 7.20, 180),
('Farinha de Amêndoas', 1, 1, 5, 15, 50, 35.00, 90),

-- AÇÚCARES
('Açúcar Refinado', 2, 1, 30, 120, 300, 2.80, 365),
('Açúcar Cristal', 2, 1, 25, 100, 250, 2.50, 365),
('Açúcar Mascavo', 2, 1, 15, 45, 100, 4.50, 180),
('Açúcar de Confeiteiro', 2, 1, 10, 30, 80, 5.20, 365),
('Mel', 2, 3, 5, 20, 50, 25.00, 730),
('Melado de Cana', 2, 3, 3, 10, 30, 12.00, 180),

-- GORDURAS
('Manteiga Sem Sal', 3, 1, 20, 60, 150, 28.00, 45),
('Manteiga Com Sal', 3, 1, 15, 50, 120, 26.00, 45),
('Margarina', 3, 1, 10, 40, 100, 12.00, 90),
('Óleo de Girassol', 3, 3, 8, 30, 80, 8.50, 365),
('Azeite de Oliva', 3, 3, 5, 15, 40, 35.00, 730),

-- OVOS E LATICÍNIOS
('Ovos Brancos', 4, 5, 100, 300, 600, 0.75, 30),
('Ovos Vermelhos', 4, 5, 80, 250, 500, 0.85, 30),
('Leite Integral', 4, 3, 20, 80, 200, 4.20, 7),
('Creme de Leite', 4, 5, 15, 50, 120, 3.80, 30),
('Queijo Cream Cheese', 4, 1, 5, 20, 50, 22.00, 45),
('Iogurte Natural', 4, 1, 8, 30, 80, 6.50, 30),

-- FERMENTOS
('Fermento Biológico Fresco', 5, 1, 2, 8, 20, 12.00, 30),
('Fermento Biológico Seco', 5, 2, 0.5, 2, 10, 18.00, 365),
('Fermento Químico', 5, 2, 1, 4, 15, 8.50, 365),

-- CONDIMENTOS
('Sal Refinado', 6, 1, 10, 40, 100, 1.50, 730),
('Sal Marinho', 6, 1, 5, 20, 50, 4.50, 730),
('Canela em Pó', 6, 2, 0.3, 1.5, 5, 15.00, 365),
('Noz Moscada', 6, 2, 0.2, 1, 3, 25.00, 365),
('Baunilha em Pó', 6, 2, 0.15, 0.8, 2, 45.00, 365),

-- FRUTAS E RECHEIOS
('Uvas Passas', 7, 1, 3, 12, 30, 18.00, 180),
('Damasco Seco', 7, 1, 2, 8, 20, 32.00, 180),
('Geleia de Morango', 7, 1, 5, 20, 50, 12.00, 180),
('Doce de Leite', 7, 1, 8, 25, 60, 15.00, 90),
('Creme de Avelã', 7, 1, 3, 10, 25, 28.00, 365),

-- CHOCOLATES
('Chocolate em Pó', 8, 1, 10, 35, 80, 22.00, 365),
('Chocolate Meio Amargo', 8, 1, 5, 20, 50, 38.00, 365),
('Chocolate ao Leite', 8, 1, 5, 20, 50, 32.00, 365),
('Gotas de Chocolate', 8, 1, 3, 15, 40, 28.00, 365),
('Cacau em Pó 100%', 8, 1, 2, 10, 25, 45.00, 365),

-- ESSÊNCIAS
('Essência de Baunilha', 9, 4, 0.2, 1, 3, 12.00, 730),
('Essência de Limão', 9, 4, 0.15, 0.8, 2, 10.00, 730),
('Essência de Laranja', 9, 4, 0.15, 0.7, 2, 11.00, 730);
GO

-- Inserir Usuários (senhas são apenas exemplos - em produção usar hash real)
INSERT INTO Usuarios (nome_usuario, login, senha_hash, email, tipo_usuario) VALUES
('Carlos Silva', 'carlos.silva', 'HASH_SENHA_ADMIN', 'carlos.silva@padaria.com', 'ADMIN'),
('Maria Santos', 'maria.santos', 'HASH_SENHA_GESTOR', 'maria.santos@padaria.com', 'GESTOR'),
('João Padeiro', 'joao.padeiro', 'HASH_SENHA_CHEF', 'joao.padeiro@padaria.com', 'CHEF'),
('Ana Costa', 'ana.costa', 'HASH_SENHA_OPERADOR', 'ana.costa@padaria.com', 'OPERADOR'),
('Pedro Ferreira', 'pedro.ferreira', 'HASH_SENHA_OPERADOR', 'pedro.ferreira@padaria.com', 'OPERADOR');
GO

-- Inserir Lotes para alguns produtos
DECLARE @hoje DATE = GETDATE();

INSERT INTO Lotes (id_produto, numero_lote, id_fornecedor, data_entrada, data_validade, quantidade_inicial, quantidade_atual, preco_compra) VALUES
(1, 'LT-FT1-2025-001', 1, @hoje, DATEADD(day, 180, @hoje), 200, 150, 3.20),
(2, 'LT-FTI-2025-001', 1, @hoje, DATEADD(day, 120, @hoje), 100, 80, 3.90),
(8, 'LT-ACR-2025-001', 2, @hoje, DATEADD(day, 365, @hoje), 150, 120, 2.50),
(14, 'LT-MAN-2025-001', 3, @hoje, DATEADD(day, 45, @hoje), 80, 60, 25.00),
(20, 'LT-OVO-2025-001', 4, @hoje, DATEADD(day, 30, @hoje), 400, 300, 0.65),
(22, 'LT-LEI-2025-001', 3, @hoje, DATEADD(day, 7, @hoje), 100, 80, 3.80),
(26, 'LT-FBF-2025-001', 1, @hoje, DATEADD(day, 30, @hoje), 10, 8, 10.00);

-- Adicionar mais lotes com datas de validade variadas
INSERT INTO Lotes (id_produto, numero_lote, id_fornecedor, data_entrada, data_validade, quantidade_inicial, quantidade_atual, preco_compra) VALUES
(1, 'LT-FT1-2024-050', 1, DATEADD(day, -60, @hoje), DATEADD(day, 15, @hoje), 200, 45, 3.10),
(8, 'LT-ACR-2024-080', 2, DATEADD(day, -30, @hoje), DATEADD(day, 300, @hoje), 150, 95, 2.45),
(20, 'LT-OVO-2025-002', 4, DATEADD(day, -5, @hoje), DATEADD(day, 25, @hoje), 400, 380, 0.68);
GO

PRINT 'Dados iniciais inseridos com sucesso!';
GO
