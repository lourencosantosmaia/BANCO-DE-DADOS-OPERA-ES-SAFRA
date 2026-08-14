-- =========================================================================
-- BANCO DE DADOS: OPERAÇÕES SAFRA
-- =========================================================================

-- 1. Criação do Banco de Dados
DROP DATABASE IF EXISTS operacoes_safra;

CREATE DATABASE operacoes_safra
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE operacoes_safra;

-- 2. Tabela de Usuários
CREATE TABLE IF NOT EXISTS usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    cargo VARCHAR(50) DEFAULT 'Operador',
    ativo TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Cadastrar/Atualizar usuário padrão (Email: operador@safra.com | Senha: 123456)
INSERT INTO usuarios (nome, email, senha, cargo) 
VALUES ('Operador Balança', 'operador@safra.com', '123456', 'Operador de Balança')
ON DUPLICATE KEY UPDATE senha = '123456';

-- 3. Tabela de Produtores
CREATE TABLE IF NOT EXISTS produtores (
    id_produtor INT AUTO_INCREMENT,
    cpf_cnpj VARCHAR(18) NOT NULL,
    razao_social VARCHAR(150) NOT NULL,
    inscricao_estadual VARCHAR(20) DEFAULT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    PRIMARY KEY (id_produtor),
    UNIQUE KEY idx_produtores_cpf_cnpj (cpf_cnpj),
    INDEX idx_produtores_razao_social (razao_social)
) ENGINE=InnoDB;

-- 4. Tabela de Commodities (Grãos)
CREATE TABLE IF NOT EXISTS commodities (
    id_commodity INT AUTO_INCREMENT,
    descricao VARCHAR(100) NOT NULL,
    variedade VARCHAR(50) DEFAULT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    PRIMARY KEY (id_commodity),
    UNIQUE KEY idx_commodity_desc_var (descricao, variedade)
) ENGINE=InnoDB;

-- 5. Tabela de Recebimentos (Tickets de Balança)
CREATE TABLE IF NOT EXISTS recebimentos (
    id_ticket BIGINT AUTO_INCREMENT,
    fk_produtor INT NOT NULL,
    fk_commodity INT NOT NULL,
    placa_veiculo VARCHAR(10) NOT NULL,
    peso_bruto_kg DECIMAL(12, 3) NOT NULL,
    peso_tara_kg DECIMAL(12, 3) NOT NULL,
    
    -- Coluna gerada virtualmente
    peso_liquido_kg DECIMAL(12, 3) GENERATED ALWAYS AS (peso_bruto_kg - peso_tara_kg) STORED,
    
    status_operacao ENUM('EM_ANALISE', 'APROVADO', 'REPROVADO', 'DESCARREGADO') NOT NULL DEFAULT 'EM_ANALISE',
    data_entrada TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    PRIMARY KEY (id_ticket),
    UNIQUE KEY uk_ticket_duplicado (fk_produtor, placa_veiculo, data_entrada),
    
    CONSTRAINT fk_recebimentos_produtor 
        FOREIGN KEY (fk_produtor) REFERENCES produtores(id_produtor) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_recebimentos_commodity 
        FOREIGN KEY (fk_commodity) REFERENCES commodities(id_commodity) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
        
    CONSTRAINT chk_pesos_validos CHECK (peso_bruto_kg > peso_tara_kg AND peso_tara_kg >= 0),
    
    INDEX idx_recebimentos_datas (data_entrada),
    INDEX idx_recebimentos_status (status_operacao)
) ENGINE=InnoDB;

-- 6. View para Relatório Operacional
CREATE OR REPLACE VIEW vw_relatorio_operacoes_safra AS
SELECT 
    r.id_ticket AS ticket,
    p.razao_social AS produtor,
    p.cpf_cnpj AS documento_produtor,
    c.descricao AS commodity,
    c.variedade AS variedade_grao,
    r.placa_veiculo AS placa,
    r.peso_bruto_kg AS peso_bruto,
    r.peso_tara_kg AS peso_tara,
    r.peso_liquido_kg AS peso_liquido,
    r.status_operacao AS status,
    r.data_entrada AS data_operacao
FROM recebimentos r
INNER JOIN produtores p ON r.fk_produtor = p.id_produtor
INNER JOIN commodities c ON r.fk_commodity = c.id_commodity;

-- =========================================================================
-- POVOAMENTO INICIAL DE DADOS
-- =========================================================================

-- Produtores
INSERT IGNORE INTO produtores (cpf_cnpj, razao_social, inscricao_estadual) VALUES 
('12.345.678/0001-90', 'Agropecuária Vale do Sul Ltda', '123456789'),
('98.765.432/0001-10', 'Fazenda Santa Maria - João da Silva', '987654321'),
('45.678.912/0001-55', 'Cooperativa Agrícola Regional', '456123789'),
('11.222.333/0001-44', 'Sementes Progresso S/A', '112233445'),
('22.333.444/0001-55', 'Fazenda Planalto do Jacuí', '223344556'),
('33.444.555/0001-66', 'Agro Ouro Verde Ltda', '334455667'),
('44.555.666/0001-77', 'Granja e Fazenda Esperança', '445566778'),
('55.666.777/0001-88', 'Agrícola Coxilha Grande', '556677889'),
('66.777.888/0001-99', 'Fazenda Vista Alegre', '667788990'),
('77.888.999/0001-00', 'Cooperativa Agroindustrial Pampa', '778899001'),
('88.999.000/0001-11', 'Fazenda Boa Vista da Serra', '889900112'),
('99.000.111/0001-22', 'Agropecuária São José', '990011223'),
('10.111.222/0001-33', 'Fazenda Campo Novo', '101112233'),
('20.222.333/0001-44', 'Cooperativa Tritícola Gaúcha', '202223344'),
('30.333.444/0001-55', 'Fazenda Terra Roxa', '303334455'),
('40.444.555/0001-66', 'Agropecuária Modelo', '404445566'),
('50.555.666/0001-77', 'Fazenda Bela Vista do Sul', '505556677'),
('60.666.777/0001-88', 'Agrícola Sete Passos', '606667788'),
('70.777.888/0001-99', 'Fazenda Primavera Agrícola', '707778899'),
('80.888.999/0001-00', 'Cooperativa Regional de Grãos', '808889900'),
('12.111.222/0001-01', 'Fazenda Rincão Bonito', '121112221'),
('23.222.333/0001-02', 'Agropecuária Santa Lúcia', '232223332'),
('34.333.444/0001-03', 'Fazenda Coxilha Alta', '343334443'),
('45.444.555/0001-04', 'Cooperativa Agrícola Central', '454445554'),
('56.555.666/0001-05', 'Fazenda São Miguel', '565556665'),
('67.666.777/0001-06', 'Agropecuária Três Pinheiros', '676667776'),
('78.777.888/0001-07', 'Fazenda Nova Aurora', '787778887'),
('89.888.999/0001-08', 'Agrícola Vale Verde', '898889998'),
('90.999.000/0001-09', 'Fazenda Monte Alverne', '909990009'),
('13.111.222/0001-10', 'Cooperativa Agropecuária do Vale', '131112220'),
('24.222.333/0001-11', 'Fazenda Sol Nascente', '242223331'),
('35.333.444/0001-12', 'Agropecuária Passo Fundo', '353334442'),
('46.444.555/0001-13', 'Fazenda São Pedro', '464445553'),
('57.555.666/0001-14', 'Agrícola Campo Verde', '575556664'),
('68.666.777/0001-15', 'Fazenda Rancho Alegre', '686667775'),
('79.777.888/0001-16', 'Cooperativa Agrícola do Sul', '797778886'),
('80.999.111/0001-17', 'Fazenda Alto Uruguai', '809991117'),
('91.000.222/0001-18', 'Agropecuária Guarani', '910002228'),
('14.222.333/0001-19', 'Fazenda Figueira do Sul', '142223339'),
('25.333.444/0001-20', 'Agrícola Santa Cruz', '253334440');

-- Commodities
INSERT IGNORE INTO commodities (descricao, variedade) VALUES 
('Soja', 'Intacta RR2 PRO'),
('Soja', 'Brasmax Foco iPRO'),
('Soja', 'Monsoy M6410 I2X'),
('Soja', 'TMG 7063 IPRO'),
('Soja', 'Nidera NS 7709'),
('Soja', 'DonMario 68i68'),
('Soja', 'BMX Garra IPRO'),
('Soja', 'KWS K6410 IPRO'),
('Soja', 'Golden Harvest GH2076'),
('Soja', 'Pioneer P95R51'),
('Soja', 'LG 60163 I2X'),
('Soja', 'Embrapa BRS 5601RR'),
('Soja', 'FT Semente FT2015'),
('Milho', 'Híbrido KWS K9608'),
('Milho', 'DKB 360 PRO3'),
('Milho', 'Pioneer P3707VYH'),
('Milho', 'Morgan MG580'),
('Milho', 'Agroceres AG 8480'),
('Milho', 'Brevant B2433PWU'),
('Milho', 'Sygenta VIPTERA 3'),
('Milho', 'KWS VIP3'),
('Milho', 'LG 3040 VIP3'),
('Milho', 'Embrapa BRS 2022'),
('Milho', 'Biomatrix BM 709'),
('Trigo', 'TBIO Audaz'),
('Trigo', 'TBIO Tormenta'),
('Trigo', 'ORS Absoluto'),
('Trigo', 'ORS Cienaga'),
('Trigo', 'LG Oro'),
('Trigo', 'Embrapa BRS 394'),
('Trigo', 'Biotrigo TBIO Ponteiro'),
('Trigo', 'Biaseed BS Premium'),
('Arroz', 'IRGA 424 RI'),
('Arroz', 'BRS Pampa CL'),
('Arroz', 'Guri INTA CL'),
('Arroz', 'IRGA 430'),
('Arroz', 'Ecovap CL'),
('Arroz', 'BRS A704'),
('Aveia', 'Ursa Preta'),
('Aveia', 'IPR 61'),
('Aveia', 'BRS Centauro'),
('Aveia', 'UFRGS 18'),
('Cevada', 'BRS Brau'),
('Cevada', 'Anape'),
('Cevada', 'KWS Fantex'),
('Girassol', 'SYN 045'),
('Girassol', 'Aguará 06'),
('Canola', 'NuSeed 560'),
('Canola', 'Hyola 50'),
('Sorgo', 'NuTech 1500');

-- Recebimentos Iniciais
INSERT IGNORE INTO recebimentos (fk_produtor, fk_commodity, placa_veiculo, peso_bruto_kg, peso_tara_kg, status_operacao, data_entrada) VALUES 
(34, 33, 'CCD-5566', 31500.000, 13800.000, 'APROVADO', '2026-04-03 16:30:00'),
(8,  34, 'DDE-7788', 44900.000, 15100.000, 'DESCARREGADO', '2026-04-04 08:20:00'),
(40, 35, 'EEF-9900', 45900.000, 15350.000, 'EM_ANALISE', '2026-04-04 09:00:00'),
(18, 38, 'FFG-1234', 42100.000, 14650.000, 'DESCARREGADO', '2026-04-04 09:40:00'),
(28, 37, 'GGH-5678', 29000.000, 13100.000, 'APROVADO', '2026-04-04 10:20:00'),
(34, 33, 'HHI-9012', 38900.000, 14900.000, 'DESCARREGADO', '2026-04-04 11:00:00'),
(8,  34, 'IIJ-1122', 52500.000, 16250.000, 'DESCARREGADO', '2026-04-04 11:40:00'),
(40, 35, 'JJK-3344', 33100.000, 14050.000, 'APROVADO', '2026-04-04 13:15:00'),
(18, 38, 'KKL-5566', 44600.000, 15180.000, 'DESCARREGADO', '2026-04-04 13:55:00'),
(28, 37, 'LLM-7788', 50100.000, 15900.000, 'DESCARREGADO', '2026-04-04 14:35:00'),
(40, 33, 'MMN-9900', 28100.000, 12700.000, 'REPROVADO', '2026-04-04 15:15:00'),
(34, 34, 'NNO-1234', 46200.000, 15380.000, 'EM_ANALISE', '2026-04-04 15:55:00'),
(8,  35, 'OOP-5678', 51500.000, 16080.000, 'DESCARREGADO', '2026-04-04 16:35:00'),
(18, 37, 'PPQ-9012', 32900.000, 13950.000, 'APROVADO', '2026-04-04 17:10:00'),
(28, 38, 'QQR-1122', 43900.000, 15020.000, 'DESCARREGADO', '2026-04-04 17:45:00');