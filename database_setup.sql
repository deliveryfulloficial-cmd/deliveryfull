-- Script SQL para criação do banco de dados MySQL
-- Este script cria as tabelas, define chaves primárias, chaves estrangeiras e índices.

-- Recomenda-se criar um banco de dados antes de executar este script, por exemplo:
-- CREATE DATABASE `vila_pizza_saas`;
-- USE `vila_pizza_saas`;

-- Desativação temporária das verificações de chave estrangeira para permitir a recriação limpa
SET FOREIGN_KEY_CHECKS = 0;

-- 1. Tabela: Planos (Painel-Gestão)
DROP TABLE IF EXISTS `Planos`;
CREATE TABLE `Planos` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `nome_plano` VARCHAR(100) NOT NULL,
    `descricao` TEXT,
    `preco_mensal` DECIMAL(10,2) NOT NULL,
    `limites_funcionalidades` JSON, -- Ex: {"pedidos_ilimitados": true, "produtos_max": 100}
    `ativo` BOOLEAN DEFAULT TRUE,
    `data_cadastro` DATETIME DEFAULT CURRENT_TIMESTAMP,
    `data_atualizacao` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 2. Tabela: Estabelecimentos (Painel-Gestão)
DROP TABLE IF EXISTS `Estabelecimentos`;
CREATE TABLE `Estabelecimentos` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `nome_fantasia` VARCHAR(255) NOT NULL,
    `razao_social` VARCHAR(255),
    `cnpj_cpf` VARCHAR(18) UNIQUE NOT NULL,
    `endereco_completo` TEXT,
    `telefone_whatsapp` VARCHAR(20),
    `email` VARCHAR(255) UNIQUE NOT NULL,
    `plano_id` INT NOT NULL,
    `status` ENUM('ativo', 'inativo', 'pendente') DEFAULT 'pendente',
    `data_cadastro` DATETIME DEFAULT CURRENT_TIMESTAMP,
    `data_atualizacao` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `fuso_horario` VARCHAR(50) DEFAULT 'America/Sao_Paulo',
    `recado_carrinho_titulo` VARCHAR(255),
    `recado_carrinho_descricao` TEXT,
    `pedido_minimo` DECIMAL(10,2) DEFAULT 0.00,
    `tempo_preparo_min` INT DEFAULT 40,
    `entrega_ativa` BOOLEAN DEFAULT TRUE,
    `retirada_ativa` BOOLEAN DEFAULT TRUE,
    `pedidos_agendados_ativos` BOOLEAN DEFAULT TRUE,
    `exigir_cep` BOOLEAN DEFAULT TRUE,
    `alertas_whatsapp_ativos` BOOLEAN DEFAULT TRUE,
    `copia_pedidos_whatsapp_ativa` BOOLEAN DEFAULT FALSE,
    `pix_estatico_chave` VARCHAR(255),
    FOREIGN KEY (`plano_id`) REFERENCES `Planos`(`id`) ON DELETE RESTRICT
);
CREATE INDEX `idx_estabelecimentos_cnpj_cpf` ON `Estabelecimentos` (`cnpj_cpf`);
CREATE INDEX `idx_estabelecimentos_email` ON `Estabelecimentos` (`email`);
CREATE INDEX `idx_estabelecimentos_plano_id` ON `Estabelecimentos` (`plano_id`);

-- 3. Tabela: Usuarios (Painel-ADM e Painel-Gestão)
DROP TABLE IF EXISTS `Usuarios`;
CREATE TABLE `Usuarios` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT, -- NULLABLE para usuários do Painel-Gestão
    `nome` VARCHAR(255) NOT NULL,
    `email` VARCHAR(255) UNIQUE NOT NULL,
    `senha_hash` VARCHAR(255) NOT NULL,
    `tipo_usuario` ENUM('admin_saas', 'gerente_estabelecimento', 'funcionario_estabelecimento') NOT NULL,
    `data_cadastro` DATETIME DEFAULT CURRENT_TIMESTAMP,
    `data_atualizacao` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_usuarios_email` ON `Usuarios` (`email`);
CREATE INDEX `idx_usuarios_estabelecimento_id` ON `Usuarios` (`estabelecimento_id`);

-- 4. Tabela: Clientes (Painel-ADM)
DROP TABLE IF EXISTS `Clientes`;
CREATE TABLE `Clientes` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT NOT NULL,
    `nome` VARCHAR(255) NOT NULL,
    `telefone` VARCHAR(20) NOT NULL,
    `email` VARCHAR(255),
    `data_cadastro` DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_clientes_estabelecimento_id` ON `Clientes` (`estabelecimento_id`);
CREATE INDEX `idx_clientes_telefone` ON `Clientes` (`telefone`);

-- 5. Tabela: Enderecos_Cliente (Painel-ADM)
DROP TABLE IF EXISTS `Enderecos_Cliente`;
CREATE TABLE `Enderecos_Cliente` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `cliente_id` INT NOT NULL,
    `rua` VARCHAR(255) NOT NULL,
    `numero` VARCHAR(50),
    `complemento` VARCHAR(255),
    `bairro` VARCHAR(255) NOT NULL,
    `cidade` VARCHAR(255) NOT NULL,
    `estado` VARCHAR(2) NOT NULL,
    `cep` VARCHAR(10) NOT NULL,
    `referencia` TEXT,
    `principal` BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (`cliente_id`) REFERENCES `Clientes`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_enderecos_cliente_cliente_id` ON `Enderecos_Cliente` (`cliente_id`);
CREATE INDEX `idx_enderecos_cliente_cep` ON `Enderecos_Cliente` (`cep`);

-- 6. Tabela: Categorias_Produto (Painel-ADM)
DROP TABLE IF EXISTS `Categorias_Produto`;
CREATE TABLE `Categorias_Produto` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT NOT NULL,
    `nome_categoria` VARCHAR(255) NOT NULL,
    `ordem` INT DEFAULT 0,
    `ativo` BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_categorias_produto_estabelecimento_id` ON `Categorias_Produto` (`estabelecimento_id`);

-- 7. Tabela: Produtos (Painel-ADM)
DROP TABLE IF EXISTS `Produtos`;
CREATE TABLE `Produtos` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT NOT NULL,
    `categoria_id` INT NOT NULL,
    `nome` VARCHAR(255) NOT NULL,
    `descricao` TEXT,
    `preco` DECIMAL(10,2) NOT NULL,
    `imagem_url` VARCHAR(255),
    `disponivel` BOOLEAN DEFAULT TRUE,
    `data_cadastro` DATETIME DEFAULT CURRENT_TIMESTAMP,
    `data_atualizacao` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`categoria_id`) REFERENCES `Categorias_Produto`(`id`) ON DELETE RESTRICT
);
CREATE INDEX `idx_produtos_estabelecimento_id` ON `Produtos` (`estabelecimento_id`);
CREATE INDEX `idx_produtos_categoria_id` ON `Produtos` (`categoria_id`);
CREATE INDEX `idx_produtos_nome` ON `Produtos` (`nome`);

-- 8. Tabela: Grupos_Adicionais (Painel-ADM)
DROP TABLE IF EXISTS `Grupos_Adicionais`;
CREATE TABLE `Grupos_Adicionais` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT NOT NULL,
    `nome_grupo` VARCHAR(255) NOT NULL,
    `tipo_selecao` ENUM('unico', 'multiplo') DEFAULT 'multiplo',
    `min_selecao` INT DEFAULT 0,
    `max_selecao` INT DEFAULT 0,
    `ordem` INT DEFAULT 0,
    `disponivel` BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_grupos_adicionais_estabelecimento_id` ON `Grupos_Adicionais` (`estabelecimento_id`);

-- 9. Tabela: Adicionais (Painel-ADM)
DROP TABLE IF EXISTS `Adicionais`;
CREATE TABLE `Adicionais` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `grupo_adicional_id` INT NOT NULL,
    `nome` VARCHAR(255) NOT NULL,
    `descricao` TEXT,
    `preco` DECIMAL(10,2) NOT NULL,
    `imagem_url` VARCHAR(255),
    `disponivel` BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (`grupo_adicional_id`) REFERENCES `Grupos_Adicionais`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_adicionais_grupo_adicional_id` ON `Adicionais` (`grupo_adicional_id`);
CREATE INDEX `idx_adicionais_nome` ON `Adicionais` (`nome`);

-- 10. Tabela: Produto_Grupo_Adicional (Tabela de Junção)
DROP TABLE IF EXISTS `Produto_Grupo_Adicional`;
CREATE TABLE `Produto_Grupo_Adicional` (
    `produto_id` INT NOT NULL,
    `grupo_adicional_id` INT NOT NULL,
    PRIMARY KEY (`produto_id`, `grupo_adicional_id`),
    FOREIGN KEY (`produto_id`) REFERENCES `Produtos`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`grupo_adicional_id`) REFERENCES `Grupos_Adicionais`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_pga_produto_id` ON `Produto_Grupo_Adicional` (`produto_id`);
CREATE INDEX `idx_pga_grupo_adicional_id` ON `Produto_Grupo_Adicional` (`grupo_adicional_id`);

-- 11. Tabela: Pedidos (Painel-ADM)
DROP TABLE IF EXISTS `Pedidos`;
CREATE TABLE `Pedidos` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT NOT NULL,
    `cliente_id` INT, -- NULLABLE se o pedido for feito por um cliente não cadastrado ou convidado
    `codigo_pedido` VARCHAR(50) UNIQUE NOT NULL,
    `data_hora_pedido` DATETIME DEFAULT CURRENT_TIMESTAMP,
    `data_hora_agendamento` DATETIME,
    `tipo_pedido` ENUM('delivery', 'retirada', 'mesa') NOT NULL,
    `status_pedido` ENUM('novo', 'em_preparo', 'saiu_entrega', 'pronto_retirada', 'concluido', 'cancelado') DEFAULT 'novo',
    `valor_total` DECIMAL(10,2) NOT NULL,
    `taxa_entrega` DECIMAL(10,2) DEFAULT 0.00,
    `taxa_pagamento_extra` DECIMAL(10,2) DEFAULT 0.00,
    `desconto_cupom` DECIMAL(10,2) DEFAULT 0.00,
    `forma_pagamento` VARCHAR(50) NOT NULL,
    `observacoes` TEXT,
    `endereco_entrega` TEXT,
    `bairro_entrega` VARCHAR(255),
    `numero_entrega` VARCHAR(50),
    `referencia_entrega` TEXT,
    `mesa_numero` VARCHAR(10),
    `justificativa_cancelamento` TEXT,
    `comprovante_pagamento_url` VARCHAR(255),
    `data_atualizacao` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`cliente_id`) REFERENCES `Clientes`(`id`) ON DELETE SET NULL
);
CREATE INDEX `idx_pedidos_estabelecimento_id` ON `Pedidos` (`estabelecimento_id`);
CREATE INDEX `idx_pedidos_cliente_id` ON `Pedidos` (`cliente_id`);
CREATE INDEX `idx_pedidos_codigo_pedido` ON `Pedidos` (`codigo_pedido`);
CREATE INDEX `idx_pedidos_status_pedido` ON `Pedidos` (`status_pedido`);
CREATE INDEX `idx_pedidos_data_hora_pedido` ON `Pedidos` (`data_hora_pedido`);

-- 12. Tabela: Itens_Pedido (Painel-ADM)
DROP TABLE IF EXISTS `Itens_Pedido`;
CREATE TABLE `Itens_Pedido` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `pedido_id` INT NOT NULL,
    `produto_id` INT NOT NULL,
    `quantidade` INT NOT NULL,
    `preco_unitario` DECIMAL(10,2) NOT NULL,
    `observacoes` TEXT,
    FOREIGN KEY (`pedido_id`) REFERENCES `Pedidos`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`produto_id`) REFERENCES `Produtos`(`id`) ON DELETE RESTRICT
);
CREATE INDEX `idx_itens_pedido_pedido_id` ON `Itens_Pedido` (`pedido_id`);
CREATE INDEX `idx_itens_pedido_produto_id` ON `Itens_Pedido` (`produto_id`);

-- 13. Tabela: Adicionais_Pedido (Painel-ADM)
DROP TABLE IF EXISTS `Adicionais_Pedido`;
CREATE TABLE `Adicionais_Pedido` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `item_pedido_id` INT NOT NULL,
    `adicional_id` INT NOT NULL,
    `quantidade` INT NOT NULL,
    `preco_unitario` DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (`item_pedido_id`) REFERENCES `Itens_Pedido`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`adicional_id`) REFERENCES `Adicionais`(`id`) ON DELETE RESTRICT
);
CREATE INDEX `idx_adicionais_pedido_item_pedido_id` ON `Adicionais_Pedido` (`item_pedido_id`);
CREATE INDEX `idx_adicionais_pedido_adicional_id` ON `Adicionais_Pedido` (`adicional_id`);

-- 14. Tabela: Horarios_Funcionamento (Painel-ADM)
DROP TABLE IF EXISTS `Horarios_Funcionamento`;
CREATE TABLE `Horarios_Funcionamento` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT NOT NULL,
    `dia_semana` ENUM('dom', 'seg', 'ter', 'qua', 'qui', 'sex', 'sab') NOT NULL,
    `hora_abertura` TIME NOT NULL,
    `hora_fechamento` TIME NOT NULL,
    `tipo_servico` ENUM('delivery', 'retirada', 'mesa', 'geral') DEFAULT 'geral',
    `ativo` BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_horarios_estabelecimento_id` ON `Horarios_Funcionamento` (`estabelecimento_id`);
CREATE INDEX `idx_horarios_dia_semana` ON `Horarios_Funcionamento` (`dia_semana`);

-- 15. Tabela: Bairros_Entrega (Painel-ADM)
DROP TABLE IF EXISTS `Bairros_Entrega`;
CREATE TABLE `Bairros_Entrega` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT NOT NULL,
    `nome_bairro` VARCHAR(255) NOT NULL,
    `taxa_entrega` DECIMAL(10,2) NOT NULL,
    `tempo_estimado_min` INT,
    `disponivel` BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_bairros_entrega_estabelecimento_id` ON `Bairros_Entrega` (`estabelecimento_id`);
CREATE INDEX `idx_bairros_entrega_nome_bairro` ON `Bairros_Entrega` (`nome_bairro`);

-- 16. Tabela: Cupons (Painel-ADM)
DROP TABLE IF EXISTS `Cupons`;
CREATE TABLE `Cupons` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT NOT NULL,
    `codigo_cupom` VARCHAR(50) UNIQUE NOT NULL,
    `tipo_desconto` ENUM('percentual', 'fixo') NOT NULL,
    `valor_desconto` DECIMAL(10,2) NOT NULL,
    `valor_minimo_pedido` DECIMAL(10,2) DEFAULT 0.00,
    `data_inicio` DATETIME NOT NULL,
    `data_fim` DATETIME NOT NULL,
    `limite_uso` INT, -- NULL para ilimitado
    `usos_atuais` INT DEFAULT 0,
    `ativo` BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_cupons_estabelecimento_id` ON `Cupons` (`estabelecimento_id`);
CREATE INDEX `idx_cupons_codigo_cupom` ON `Cupons` (`codigo_cupom`);
CREATE INDEX `idx_cupons_data_fim` ON `Cupons` (`data_fim`);

-- 17. Tabela: Usos_Cupom (Painel-ADM)
DROP TABLE IF EXISTS `Usos_Cupom`;
CREATE TABLE `Usos_Cupom` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `cupom_id` INT NOT NULL,
    `pedido_id` INT NOT NULL,
    `data_uso` DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`cupom_id`) REFERENCES `Cupons`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`pedido_id`) REFERENCES `Pedidos`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_usos_cupom_cupom_id` ON `Usos_Cupom` (`cupom_id`);
CREATE INDEX `idx_usos_cupom_pedido_id` ON `Usos_Cupom` (`pedido_id`);

-- 18. Tabela: Integracoes (Painel-ADM)
DROP TABLE IF EXISTS `Integracoes`;
CREATE TABLE `Integracoes` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT NOT NULL,
    `tipo_integracao` ENUM('ifood', 'telegram', 'whatsapp_api', 'google_tag_manager', 'facebook_pixel', 'impressao_automatica', 'cardapio_ai', 'gateway_pagamento') NOT NULL,
    `configuracao_json` JSON, -- Armazena chaves de API, tokens, etc.
    `ativa` BOOLEAN DEFAULT FALSE,
    `data_atualizacao` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_integracoes_estabelecimento_id` ON `Integracoes` (`estabelecimento_id`);
CREATE INDEX `idx_integracoes_tipo_integracao` ON `Integracoes` (`tipo_integracao`);

-- 19. Tabela: Pagamentos_Metodos (Painel-ADM)
DROP TABLE IF EXISTS `Pagamentos_Metodos`;
CREATE TABLE `Pagamentos_Metodos` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT NOT NULL,
    `nome_metodo` VARCHAR(50) NOT NULL,
    `tipo_metodo` ENUM('dinheiro', 'pix', 'credito', 'debito', 'vale_refeicao', 'vale_alimentacao') NOT NULL,
    `taxa_extra_percentual` DECIMAL(5,2) DEFAULT 0.00,
    `disponivel_entrega` BOOLEAN DEFAULT TRUE,
    `disponivel_retirada` BOOLEAN DEFAULT TRUE,
    `disponivel_online` BOOLEAN DEFAULT FALSE,
    `ativo` BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_pagamentos_metodos_estabelecimento_id` ON `Pagamentos_Metodos` (`estabelecimento_id`);
CREATE INDEX `idx_pagamentos_metodos_nome_metodo` ON `Pagamentos_Metodos` (`nome_metodo`);

-- 20. Tabela: Sessoes_Mesa (Painel-ADM)
DROP TABLE IF EXISTS `Sessoes_Mesa`;
CREATE TABLE `Sessoes_Mesa` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT NOT NULL,
    `numero_mesa` VARCHAR(10) NOT NULL,
    `qr_code_url` VARCHAR(255) UNIQUE NOT NULL,
    `data_criacao` DATETIME DEFAULT CURRENT_TIMESTAMP,
    `ativa` BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_sessoes_mesa_estabelecimento_id` ON `Sessoes_Mesa` (`estabelecimento_id`);
CREATE INDEX `idx_sessoes_mesa_numero_mesa` ON `Sessoes_Mesa` (`numero_mesa`);

-- 21. Tabelas: Satisfação do Cliente (Painel-ADM e Público)
DROP TABLE IF EXISTS `Satisfacao_Config`;
CREATE TABLE `Satisfacao_Config` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT NOT NULL,
    `ativo` BOOLEAN DEFAULT FALSE,
    `delay_min` INT DEFAULT 60,
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_satisfacao_config_estabelecimento_id` ON `Satisfacao_Config` (`estabelecimento_id`);

DROP TABLE IF EXISTS `Satisfacao_Formularios`;
CREATE TABLE `Satisfacao_Formularios` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT NOT NULL,
    `titulo` VARCHAR(255) NOT NULL,
    `ativo` BOOLEAN DEFAULT TRUE,
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_satisfacao_forms_estabelecimento_id` ON `Satisfacao_Formularios` (`estabelecimento_id`);

DROP TABLE IF EXISTS `Satisfacao_Perguntas`;
CREATE TABLE `Satisfacao_Perguntas` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `formulario_id` INT NOT NULL,
    `tipo` ENUM('nota', 'texto', 'sim_nao') NOT NULL DEFAULT 'nota',
    `pergunta` VARCHAR(500) NOT NULL,
    `ordem` INT DEFAULT 0,
    `ativo` BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (`formulario_id`) REFERENCES `Satisfacao_Formularios`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_satisfacao_perguntas_formulario_id` ON `Satisfacao_Perguntas` (`formulario_id`);

DROP TABLE IF EXISTS `Satisfacao_Tokens`;
CREATE TABLE `Satisfacao_Tokens` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT NOT NULL,
    `pedido_id` INT,
    `cliente_id` INT,
    `token` VARCHAR(64) UNIQUE NOT NULL,
    `scheduled_at` DATETIME NOT NULL,
    `sent_at` DATETIME,
    `status` ENUM('pending','sent','completed','expired') DEFAULT 'pending',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`pedido_id`) REFERENCES `Pedidos`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`cliente_id`) REFERENCES `Clientes`(`id`) ON DELETE SET NULL
);
CREATE INDEX `idx_satisfacao_tokens_estabelecimento_id` ON `Satisfacao_Tokens` (`estabelecimento_id`);
CREATE INDEX `idx_satisfacao_tokens_status` ON `Satisfacao_Tokens` (`status`);

DROP TABLE IF EXISTS `Satisfacao_Respostas`;
CREATE TABLE `Satisfacao_Respostas` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estabelecimento_id` INT NOT NULL,
    `pedido_id` INT,
    `cliente_id` INT,
    `formulario_id` INT NOT NULL,
    `pergunta_id` INT NOT NULL,
    `resposta_texto` TEXT,
    `resposta_nota` INT,
    `resposta_bool` BOOLEAN,
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`estabelecimento_id`) REFERENCES `Estabelecimentos`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`pedido_id`) REFERENCES `Pedidos`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`cliente_id`) REFERENCES `Clientes`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`formulario_id`) REFERENCES `Satisfacao_Formularios`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`pergunta_id`) REFERENCES `Satisfacao_Perguntas`(`id`) ON DELETE CASCADE
);
CREATE INDEX `idx_satisfacao_respostas_estabelecimento_id` ON `Satisfacao_Respostas` (`estabelecimento_id`);
CREATE INDEX `idx_satisfacao_respostas_pedido_id` ON `Satisfacao_Respostas` (`pedido_id`);

-- Reativação das verificações de chave estrangeira
SET FOREIGN_KEY_CHECKS = 1;