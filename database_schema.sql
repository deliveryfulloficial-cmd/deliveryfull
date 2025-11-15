CREATE TABLE IF NOT EXISTS usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    estabelecimento_id INT, -- Pode ser NULL se for admin_saas
    nome VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(20),
    senha_hash VARCHAR(255) NOT NULL,
    tipo_usuario ENUM('admin_saas', 'gerente_estabelecimento', 'funcionario_estabelecimento') NOT NULL,
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);